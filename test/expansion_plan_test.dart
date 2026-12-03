import 'package:chengpian/core/utils/expansion_plan.dart';
import 'package:chengpian/core/utils/word_count.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('中文字数不计空白', () {
    expect(countWords('今天下午  下了雨'), 7);
    expect(countWords(''), 0);
  });

  test('目标超过转写两倍时先出提纲', () {
    expect(needsOutline(transcriptWords: 600, targetWords: 2000), isTrue);
    expect(needsOutline(transcriptWords: 900, targetWords: 1500), isFalse);
    expect(planFor(transcriptWords: 600, targetWords: 2000), ExpansionPlan.outlineFirst);
  });

  test('600 字写 2000 字不视为明显不够，150 字写 2000 字才是', () {
    expect(isThinMaterial(transcriptWords: 600, targetWords: 2000), isFalse);
    expect(isThinMaterial(transcriptWords: 150, targetWords: 2000), isTrue);
    expect(planFor(transcriptWords: 150, targetWords: 2000), ExpansionPlan.needMoreMaterial);
    expect(planFor(transcriptWords: 800, targetWords: 800), ExpansionPlan.direct);
  });
}
