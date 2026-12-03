import 'package:chengpian/models/compose_options.dart';
import 'package:chengpian/models/draft.dart';
import 'package:chengpian/services/export_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('简洁标准扩展映射到明确字数，自定义保持数字', () {
    expect(ArticleLength.concise.targetWords, 800);
    expect(ArticleLength.standard.targetWords, 1500);
    expect(ArticleLength.expanded.targetWords, 2000);
    final custom = const ComposeOptions().copyWith(targetWordCount: 1800);
    expect(custom.targetWordCount, 1800);
    expect(custom.isCustomTarget, isTrue);
    final viaLength = const ComposeOptions().copyWith(length: ArticleLength.expanded);
    expect(viaLength.targetWordCount, 2000);
  });

  test('导出 Markdown 与纯文本带标题', () {
    final draft = Draft(
      id: 't',
      title: '雨停在四点',
      createdAt: DateTime(2026, 12, 1),
      updatedAt: DateTime(2026, 12, 1),
      body: '下午四点，雨忽然停了。',
    );
    expect(ExportService.toMarkdown(draft), contains('# 雨停在四点'));
    expect(ExportService.toPlain(draft), startsWith('雨停在四点'));
    expect(ExportService.toPlain(draft), contains('雨忽然停了'));
  });
}
