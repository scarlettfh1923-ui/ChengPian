import 'package:chengpian/models/article_outline.dart';

/// 与提示词约定的输出格式相对应的解析。格式改了，先改提示词再改这里。
class ParsedArticle {
  const ParsedArticle({required this.title, required this.body, this.note});

  final String title;
  final String body;
  final String? note;
}

String _stripFence(String raw) {
  var text = raw.trim();
  if (text.startsWith('```')) {
    text = text.replaceFirst(RegExp(r'^```[a-zA-Z]*\n?'), '');
    if (text.endsWith('```')) {
      text = text.substring(0, text.length - 3).trim();
    }
  }
  return text.trim();
}

ParsedArticle parseTitledArticle(String raw) {
  var text = _stripFence(raw);
  String? note;
  final noteMatch = RegExp(r'^字数说明[:：]\s*(.*)$', multiLine: true).firstMatch(text);
  if (noteMatch != null) {
    note = text.substring(noteMatch.start).replaceFirst(RegExp(r'^字数说明[:：]\s*'), '').trim();
    text = text.substring(0, noteMatch.start).trim();
  }

  final titleLine = RegExp(r'^(标题[:：]\s*)(.+)$', multiLine: true);
  final match = titleLine.firstMatch(text);
  if (match != null) {
    final title = match.group(2)!.trim();
    var body = text.replaceFirst(match.group(0)!, '').trim();
    body = body.replaceFirst(RegExp(r'^正文[:：]\s*'), '');
    return ParsedArticle(title: title, body: body.trim(), note: note);
  }
  final lines = text.split('\n');
  if (lines.length >= 2 && lines.first.trim().isNotEmpty) {
    final first = lines.first.trim().replaceFirst(RegExp(r'^#+\s*'), '');
    final rest = lines.sublist(1).join('\n').trim();
    if (first.length <= 30 && rest.isNotEmpty) {
      return ParsedArticle(title: first, body: rest, note: note);
    }
  }
  return ParsedArticle(title: '', body: text, note: note);
}

ArticleOutline parseOutline(String raw) {
  final text = _stripFence(raw);

  String section(String name, {String? until}) {
    final start = RegExp('^$name[:：]\\s*', multiLine: true);
    final m = start.firstMatch(text);
    if (m == null) return '';
    final rest = text.substring(m.end);
    if (until == null) return rest.trim();
    final end = RegExp('^$until[:：]', multiLine: true).firstMatch(rest);
    if (end == null) return rest.trim();
    return rest.substring(0, end.start).trim();
  }

  List<String> bullets(String block) {
    final lines = <String>[];
    for (final line in block.split('\n')) {
      var t = line.trim().replaceFirst(RegExp(r'^[-*•、]\s*'), '');
      if (t.isEmpty) continue;
      if (RegExp(r'^(标题|已说清|点到可展开|结构|说明|素材是否足够)[:：]').hasMatch(t)) {
        continue;
      }
      lines.add(t);
    }
    return lines;
  }

  final titleBlock = section('标题', until: '已说清');
  final title = titleBlock.split('\n').first.trim();
  final enoughRaw = section('素材是否足够').trim();
  final firstToken = enoughRaw.split(RegExp(r'\s')).first;
  final sufficient = firstToken.isNotEmpty && !firstToken.contains('否');
  return ArticleOutline(
    proposedTitle: title,
    alreadyClear: bullets(section('已说清', until: '点到可展开')),
    canExpand: bullets(section('点到可展开', until: '结构')),
    structure: bullets(section('结构', until: '说明')),
    note: section('说明', until: '素材是否足够'),
    materialSufficient: sufficient,
  );
}
