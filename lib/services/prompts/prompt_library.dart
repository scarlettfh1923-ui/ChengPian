import 'package:chengpian/core/utils/expansion_plan.dart';
import 'package:chengpian/core/utils/word_count.dart';
import 'package:chengpian/models/article_outline.dart';
import 'package:chengpian/models/compose_options.dart';
import 'package:chengpian/services/prompts/banned_phrases.dart';
import 'package:chengpian/services/prompts/compose_prompt.dart';
import 'package:chengpian/services/prompts/outline_prompt.dart';

/// 成篇提示词的唯一入口。界面不要自己拼接提示词。
class PromptMessages {
  const PromptMessages({required this.system, required this.user});

  final String system;
  final String user;

  List<Map<String, String>> get chatMessages => [
        {'role': 'system', 'content': system},
        {'role': 'user', 'content': user},
      ];
}

abstract final class PromptLibrary {
  static PromptMessages outline({
    required String transcript,
    required ComposeOptions options,
    String? currentTitle,
    String? customSystem,
  }) {
    final text = stripSamplePrefix(transcript);
    return PromptMessages(
      system: _outlineSystem(options, customSystem),
      user: OutlinePrompt.user(
        transcript: text,
        options: options,
        currentTitle: currentTitle,
        transcriptWords: countWords(text),
      ),
    );
  }

  static PromptMessages compose({
    required String transcript,
    required ComposeOptions options,
    String? currentTitle,
    ArticleOutline? outline,
    String? customSystem,
  }) {
    final text = stripSamplePrefix(transcript);
    return PromptMessages(
      system: _composeSystem(options, customSystem),
      user: ComposePrompt.user(
        transcript: text,
        options: options,
        currentTitle: currentTitle,
        outline: outline,
        transcriptWords: countWords(text),
      ),
    );
  }

  static String _composeSystem(ComposeOptions options, String? custom) {
    final trimmed = (custom ?? '').trim();
    if (trimmed.isEmpty) return ComposePrompt.system(options);
    return '$trimmed\n\n${_sessionFooter(options)}';
  }

  static String _outlineSystem(ComposeOptions options, String? custom) {
    final trimmed = (custom ?? '').trim();
    if (trimmed.isEmpty) return OutlinePrompt.system;
    return '$trimmed\n\n${_outlineFooter(options)}';
  }

  static String _sessionFooter(ComposeOptions options) {
    final target = options.clampedTarget;
    final think = options.deepThinking ? '深度思考已开启' : '深度思考未开启';
    final person = options.keepFirstPerson
        ? '尽量保留第一人称'
        : '必要时可改为更客观的叙述，但不要替作者改立场';
    return [
      '【本次生成设置，请一并遵守】',
      '- 目标约 $target 字。目标字数是方向，不是填空；写不够可以略短，严禁注水。',
      '- 体裁：中文${options.style.label}。语气：${options.tone.label}。',
      '- 人称：$person。',
      '- $think。不要把思考过程写进正文。',
      '- 严禁编造转写里没有的事实、经历、数据或立场。素材不够须在「字数说明」里诚实写出。',
      BannedPhrases.promptBlock,
      '',
      '输出仍用约定格式，不要前言，不要 Markdown 代码块：',
      '',
      '标题：……',
      '',
      '正文：',
      '……',
      '',
      '字数说明：……',
    ].join('\n');
  }

  static String _outlineFooter(ComposeOptions options) {
    final target = options.clampedTarget;
    return [
      '【本次提纲设置，请一并遵守】',
      '- 目标体裁：中文${options.style.label}；目标约 $target 字。',
      '- 提纲里的每一条都必须能在转写里找到依据，不得编造。',
      '- 素材不够时，说明缺口，建议补录或调低目标字数。',
      BannedPhrases.promptBlock,
      '',
      '输出仍用约定格式：',
      '标题：……',
      '已说清：',
      '- ……',
      '点到可展开：',
      '- ……',
      '结构：',
      '- ……',
      '说明：……',
      '素材是否足够：是',
    ].join('\n');
  }
}
