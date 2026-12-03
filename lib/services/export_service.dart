import 'dart:io';

import 'package:chengpian/models/draft.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ExportDocument {
  const ExportDocument({required this.filename, required this.content, required this.mime});
  final String filename;
  final String content;
  final String mime;
}

abstract final class ExportService {
  static String toMarkdown(Draft draft) {
    final title = draft.displayTitle;
    final body = draft.body.trim().isEmpty ? draft.transcript.trim() : draft.body.trim();
    return '# $title\n\n$body\n';
  }

  static String toPlain(Draft draft) {
    final title = draft.displayTitle;
    final body = draft.body.trim().isEmpty ? draft.transcript.trim() : draft.body.trim();
    return '$title\n\n$body\n';
  }

  static ExportDocument document(Draft draft, {required bool markdown}) {
    final safe = _safeName(draft.displayTitle);
    if (markdown) {
      return ExportDocument(
        filename: '$safe.md',
        content: toMarkdown(draft),
        mime: 'text/markdown',
      );
    }
    return ExportDocument(
      filename: '$safe.txt',
      content: toPlain(draft),
      mime: 'text/plain',
    );
  }

  static Future<File> writeTemp(ExportDocument doc) async {
    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, doc.filename));
    await file.writeAsString(doc.content);
    return file;
  }

  static String _safeName(String title) {
    final t = title.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_').trim();
    if (t.isEmpty) return '成篇文稿';
    return t.length > 40 ? t.substring(0, 40) : t;
  }
}
