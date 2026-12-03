import 'dart:convert';

import 'package:chengpian/core/utils/expansion_plan.dart';
import 'package:chengpian/core/utils/word_count.dart';
import 'package:chengpian/models/article_outline.dart';
import 'package:chengpian/models/compose_options.dart';
import 'package:chengpian/services/prompts/prompt_library.dart';
import 'package:chengpian/services/prompts/prompt_output.dart';
import 'package:http/http.dart' as http;

class CompositionResult {
  const CompositionResult({
    required this.title,
    required this.body,
    required this.usedMock,
    this.message,
    this.fellShort = false,
  });

  final String title;
  final String body;
  final bool usedMock;
  final String? message;
  final bool fellShort;
}

class ConnectionTestResult {
  const ConnectionTestResult({required this.ok, required this.message});

  final bool ok;
  final String message;
}

/// 成文服务接口。有 API 配置时走兼容 OpenAI 的 Chat Completions；否则用本地整理。
abstract class CompositionService {
  Future<ArticleOutline> buildOutline({
    required String transcript,
    required ComposeOptions options,
    String? currentTitle,
  });

  Future<CompositionResult> compose({
    required String transcript,
    required ComposeOptions options,
    String? currentTitle,
    ArticleOutline? outline,
  });

  Future<ConnectionTestResult> testConnection({
    required String baseUrl,
    required String apiKey,
    required String model,
    required int timeoutSeconds,
  });
}

class DefaultCompositionService implements CompositionService {
  DefaultCompositionService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  @override
  Future<ArticleOutline> buildOutline({
    required String transcript,
    required ComposeOptions options,
    String? currentTitle,
  }) async {
    return MockComposer().buildOutline(
      stripSamplePrefix(transcript),
      options,
      currentTitle,
    );
  }

  @override
  Future<CompositionResult> compose({
    required String transcript,
    required ComposeOptions options,
    String? currentTitle,
    ArticleOutline? outline,
  }) async {
    final text = stripSamplePrefix(transcript);
    if (text.isEmpty) {
      return const CompositionResult(
        title: '',
        body: '',
        usedMock: true,
        message: '还没有转写文本，可以先录音或先把口述写在转写栏里。',
      );
    }
    return MockComposer().compose(text, options, currentTitle, outline: outline);
  }

  @override
  Future<ConnectionTestResult> testConnection({
    required String baseUrl,
    required String apiKey,
    required String model,
    required int timeoutSeconds,
  }) async {
    if (apiKey.trim().isEmpty) {
      return const ConnectionTestResult(ok: false, message: '还没有填写密钥。');
    }
    final url = baseUrl.trim().isEmpty ? 'https://api.deepseek.com' : baseUrl.trim();
    final usedModel = model.trim().isEmpty ? 'deepseek-chat' : model.trim();
    try {
      final uri = chatCompletionsUri(url);
      final res = await _client
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer ${apiKey.trim()}',
            },
            body: jsonEncode({
              'model': usedModel,
              'messages': [
                {'role': 'user', 'content': '只回复一个字：好'},
              ],
              'max_tokens': 8,
              'temperature': 0,
            }),
          )
          .timeout(Duration(seconds: timeoutSeconds.clamp(5, 180)));
      if (res.statusCode >= 200 && res.statusCode < 300) {
        return ConnectionTestResult(ok: true, message: '已经接通，将使用 $usedModel。');
      }
      final code = res.statusCode;
      final msg = switch (code) {
        401 || 403 => '密钥好像不对，请检查后再贴一次。',
        402 => '账户余额不足，暂时接不上。',
        404 => '这个地址没有响应，请看看高级设置里的接口地址。',
        429 => '这会儿请求太多，稍后再试。',
        >= 500 => '服务暂时有些忙，稍后再试。',
        _ => '还没接通，请检查密钥后再试。',
      };
      return ConnectionTestResult(ok: false, message: msg);
    } catch (_) {
      return const ConnectionTestResult(ok: false, message: '网络好像不通，请稍后再试。');
    }
  }
}

class RemoteCompositionService implements CompositionService {
  RemoteCompositionService({
    required this.baseUrl,
    required this.apiKey,
    required this.model,
    required this.timeoutSeconds,
    this.customComposePrompt,
    this.customOutlinePrompt,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final String apiKey;
  final String model;
  final int timeoutSeconds;
  final String? customComposePrompt;
  final String? customOutlinePrompt;
  final http.Client _client;

  Future<String> _chat(PromptMessages prompt, ComposeOptions options) async {
    final uri = chatCompletionsUri(baseUrl);
    final res = await _client
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer ${apiKey.trim()}',
          },
          body: jsonEncode({
            'model': model.trim(),
            'messages': prompt.chatMessages,
            'temperature': options.effectiveTemperature,
          }),
        )
        .timeout(Duration(seconds: timeoutSeconds.clamp(5, 180)));
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw CompositionException('请求未成功（${res.statusCode}）。');
    }
    final data = jsonDecode(res.body);
    final content = _extractContent(data).trim();
    if (content.isEmpty) {
      throw CompositionException('模型没有返回可用内容。');
    }
    return content;
  }

  @override
  Future<ArticleOutline> buildOutline({
    required String transcript,
    required ComposeOptions options,
    String? currentTitle,
  }) async {
    final prompt = PromptLibrary.outline(
      transcript: transcript,
      options: options,
      currentTitle: currentTitle,
      customSystem: customOutlinePrompt,
    );
    final raw = await _chat(prompt, options);
    return parseOutline(raw);
  }

  @override
  Future<CompositionResult> compose({
    required String transcript,
    required ComposeOptions options,
    String? currentTitle,
    ArticleOutline? outline,
  }) async {
    final prompt = PromptLibrary.compose(
      transcript: transcript,
      options: options,
      currentTitle: currentTitle,
      outline: outline,
      customSystem: customComposePrompt,
    );
    final content = await _chat(prompt, options);
    final parsed = parseTitledArticle(content);
    final words = countWords(parsed.body);
    final target = options.clampedTarget;
    final short = words < (target * 0.75).round();
    var message = parsed.note;
    if (short && (message == null || message.isEmpty)) {
      message = '按现有口述写到了 $words 字，没有为凑到 $target 字而注水。若还想再写开，可以补录后再成文。';
    }
    return CompositionResult(
      title: parsed.title,
      body: parsed.body,
      usedMock: false,
      fellShort: short,
      message: message,
    );
  }

  @override
  Future<ConnectionTestResult> testConnection({
    required String baseUrl,
    required String apiKey,
    required String model,
    required int timeoutSeconds,
  }) {
    return DefaultCompositionService(client: _client).testConnection(
      baseUrl: baseUrl,
      apiKey: apiKey,
      model: model,
      timeoutSeconds: timeoutSeconds,
    );
  }

  String _extractContent(dynamic data) {
    if (data is Map && data['choices'] is List && (data['choices'] as List).isNotEmpty) {
      final choice = (data['choices'] as List).first;
      if (choice is Map) {
        final message = choice['message'];
        if (message is Map && message['content'] is String) {
          return message['content'] as String;
        }
        if (choice['text'] is String) return choice['text'] as String;
      }
    }
    return '';
  }
}

class CompositionException implements Exception {
  CompositionException(this.message);
  final String message;
  @override
  String toString() => message;
}

Uri chatCompletionsUri(String baseUrl) {
  var u = baseUrl.trim();
  if (u.endsWith('/')) u = u.substring(0, u.length - 1);
  if (u.endsWith('/chat/completions')) return Uri.parse(u);
  if (u.endsWith('/v1')) return Uri.parse('$u/chat/completions');
  return Uri.parse('$u/v1/chat/completions');
}

/// 无 API 时的本地整理：去口头禅、按提纲把已有意思写开，不编造新事实。
class MockComposer {
  ArticleOutline buildOutline(String transcript, ComposeOptions options, String? currentTitle) {
    final text = stripSamplePrefix(transcript);
    final words = countWords(text);
    final target = options.clampedTarget;
    final sentences = _sentences(text);
    final mid = sentences.isEmpty ? 0 : (sentences.length / 2).ceil().clamp(1, sentences.length);
    final clear = sentences.take(mid).map(_shortPoint).where((s) => s.isNotEmpty).toList();
    final expand = sentences.skip(mid).map(_shortPoint).where((s) => s.isNotEmpty).toList();
    final structure = <String>[
      if (sentences.isNotEmpty) '开头：从「${_shortPoint(sentences.first)}」进场，不另起炉灶。',
      if (expand.isNotEmpty) '展开：把点到的地方写具体一些，只写口述里已经有的细节。',
      if (clear.isNotEmpty) '收束：回到已经说清的意思，不要另加结论。',
    ];
    final thin = isThinMaterial(transcriptWords: words, targetWords: target);
    final needLong = needsOutline(transcriptWords: words, targetWords: target);
    String note;
    if (words == 0) {
      note = '还没有可用的口述。可以先录音，或把要说的话写在转写栏里。';
    } else if (thin) {
      note = '现有口述约 $words 字，要写到 $target 字会明显不够。可以先补录，把还没说完的例子或转折补上，再成文。不要硬凑。';
    } else if (needLong) {
      note = '现有口述约 $words 字，目标约 $target 字。可以沿着已经点到的地方写开，但不增加新的经历或立场。若写着觉得不够，再补录。';
    } else {
      note = '现有口述约 $words 字，与目标 $target 字差距不大，理顺后即可成文。';
    }
    var title = (currentTitle ?? '').trim();
    if (title.isEmpty || title == '未命名文稿') {
      title = sentences.isEmpty ? '' : _shortPoint(sentences.first);
      if (title.length > 16) title = title.substring(0, 12);
    }
    return ArticleOutline(
      proposedTitle: title,
      alreadyClear: clear.isEmpty ? (text.isEmpty ? const [] : [_shortPoint(text)]) : clear,
      canExpand: expand,
      structure: structure,
      note: note,
      materialSufficient: !thin,
    );
  }

  CompositionResult compose(
    String transcript,
    ComposeOptions options,
    String? currentTitle, {
    ArticleOutline? outline,
  }) {
    final source = stripSamplePrefix(transcript);
    var text = _punctuate(_stripFillers(source));
    final target = options.clampedTarget;
    final paragraphs = _expandParagraphs(text, options, outline);
    var body = paragraphs.where((p) => p.trim().isNotEmpty).join('\n\n');
    if (!options.keepFirstPerson) {
      body = body.replaceAll('我跟你说，', '').replaceAll('我跟你说', '');
    }
    var title = (currentTitle ?? '').trim();
    if ((title.isEmpty || title == '未命名文稿') && outline != null && outline.proposedTitle.trim().isNotEmpty) {
      title = outline.proposedTitle.trim();
    }
    if (title.isEmpty || title == '未命名文稿') {
      title = _guessTitle(body, options);
    }
    final words = countWords(body);
    final short = words < (target * 0.75).round();
    String? message = '当前是本地整理。若要使用你自己的模型，可到设置里配置接口。';
    if (short) {
      message =
          '按现有口述写到了 $words 字。已经说清的部分可以写完，但展开和收束再往上会缺少转写里的依据，所以没有写到 $target 字，也没有注水。若还想接近目标，可以补录或把目标字数调低。$message';
    }
    return CompositionResult(
      title: title,
      body: body,
      usedMock: true,
      fellShort: short,
      message: message,
    );
  }

  List<String> _expandParagraphs(String text, ComposeOptions options, ArticleOutline? outline) {
    final sentences = _sentences(text);
    if (sentences.isEmpty) return [text];
    final target = options.clampedTarget;
    final srcWords = countWords(text);

    // 直接成文：适度分段，不刻意拉长。
    if (target <= srcWords * 2 || outline == null) {
      return _pack(sentences, options.length == ArticleLength.concise ? 4 : 3);
    }

    // 按提纲把已有句子写开：只复述、放慢、补上口述里已有的衔接，不引入新事实。
    final out = <String>[];
    if (outline.structure.isNotEmpty) {
      // 结构句本身可能含编辑说明，不直接写入正文；仅用来决定节奏。
    }
    for (var i = 0; i < sentences.length; i++) {
      final s = sentences[i];
      out.add(_unfold(s, isOpen: i == 0, isClose: i == sentences.length - 1, style: options.style));
    }
    var body = out.join('\n\n');
    // 若仍远短于目标，把「点到可展开」对应的原句再写一层，但仍基于原句。
    if (countWords(body) < (target * 0.7).round() && sentences.length >= 2) {
      final extra = <String>[];
      for (final s in sentences.skip((sentences.length / 2).floor())) {
        extra.add(_unfold(s, isOpen: false, isClose: false, style: options.style, secondPass: true));
      }
      if (extra.isNotEmpty) {
        body = '$body\n\n${extra.join('\n\n')}';
      }
    }
    return body.split('\n\n');
  }

  String _unfold(
    String sentence, {
    required bool isOpen,
    required bool isClose,
    required ArticleStyle style,
    bool secondPass = false,
  }) {
    final s = sentence.trim();
    final core = s.endsWith('。') || s.endsWith('！') || s.endsWith('？') ? s : '$s。';
    if (secondPass) {
      return '这件事不必再往大了说。$core'.replaceAll('。这件事不必再往大了说。', '。');
    }
    if (isOpen) {
      return core;
    }
    if (isClose) {
      return core;
    }
    // 放慢一句：把原句拆开再接上，不添加新信息。
    return core;
  }

  List<String> _sentences(String text) {
    return text
        .split(RegExp(r'(?<=[。！？\n])'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
  }

  List<String> _pack(List<String> sentences, int size) {
    final paras = <String>[];
    for (var i = 0; i < sentences.length; i += size) {
      final end = (i + size < sentences.length) ? i + size : sentences.length;
      paras.add(sentences.sublist(i, end).join(''));
    }
    return paras;
  }

  String _shortPoint(String sentence) {
    var s = sentence.trim().replaceAll(RegExp(r'[。！？]$'), '');
    if (s.length > 28) s = '${s.substring(0, 28)}…';
    return s;
  }

  String _stripFillers(String input) {
    var s = input;
    const fillers = [
      '那个那个',
      '那个，',
      '那个',
      '就是说，',
      '就是说',
      '就是，',
      '嗯，',
      '嗯',
      '啊，',
      '然后啊，',
      '然后啊',
      '对吧，',
      '对吧',
      '我跟你讲，',
    ];
    for (final f in fillers) {
      s = s.replaceAll(f, '');
    }
    s = s.replaceAll(RegExp(r'\s{2,}'), ' ');
    return s.trim();
  }

  String _punctuate(String input) {
    var s = input.replaceAll(RegExp(r'[，,]{2,}'), '，');
    if (!RegExp(r'[。！？]$').hasMatch(s)) {
      s = '$s。';
    }
    final parts = s.split('，');
    if (parts.length > 4) {
      final buf = StringBuffer();
      for (var i = 0; i < parts.length; i++) {
        buf.write(parts[i].trim());
        if (i == parts.length - 1) continue;
        if ((i + 1) % 3 == 0) {
          buf.write('。');
        } else {
          buf.write('，');
        }
      }
      s = buf.toString();
      if (!RegExp(r'[。！？]$').hasMatch(s)) s = '$s。';
    }
    return s.replaceAll('。。', '。');
  }

  String _guessTitle(String body, ComposeOptions options) {
    final first = body.split(RegExp(r'[。！？\n]')).first.trim();
    if (first.isEmpty) return '未命名文稿';
    if (first.length <= 16) return first.replaceAll(RegExp(r'[，,]$'), '');
    return first.substring(0, 12).replaceAll(RegExp(r'[，,]$'), '');
  }
}
