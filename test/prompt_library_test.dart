import 'package:chengpian/models/article_outline.dart';
import 'package:chengpian/models/compose_options.dart';
import 'package:chengpian/services/prompts/banned_phrases.dart';
import 'package:chengpian/services/prompts/prompt_library.dart';
import 'package:chengpian/services/prompts/prompt_output.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const options = ComposeOptions(targetWordCount: 2000, length: ArticleLength.expanded);

  test('提纲系统提示词包含抽取、结构边界和素材评估要求', () {
    final p = PromptLibrary.outline(
      transcript: '今天下午的会开了很久，结论还是再看看。',
      options: options,
    );
    expect(p.system, contains('已说清'));
    expect(p.system, contains('只是点到、可以展开'));
    expect(p.system, contains('如何起笔'));
    expect(p.system, contains('不得为了'));
    expect(p.system, contains('补录'));
    expect(p.system, contains('调低目标字数'));
    expect(p.system, contains('素材是否足够'));
    expect(p.user, contains('今天下午的会'));
    expect(p.user, contains('2000'));
  });

  test('成文系统提示词写入七条硬约束和禁用套话', () {
    final p = PromptLibrary.compose(
      transcript: '便利店的门帘有点脏了。',
      options: options.copyWith(deepThinking: true, style: ArticleStyle.observation),
      outline: const ArticleOutline(
        proposedTitle: '便利店的门帘',
        alreadyClear: ['门帘脏了'],
        canExpand: ['店员补货很轻'],
      ),
    );
    expect(p.system, contains('先忠实于口述'));
    expect(p.system, contains('把已经说到的点写透'));
    expect(p.system, contains('严禁编造'));
    expect(p.system, contains('目标字数是方向，不是填空'));
    expect(p.system, contains('综上所述'));
    expect(p.system, contains('值得注意的是'));
    expect(p.system, contains('敲响了警钟'));
    expect(p.system, contains('不仅仅是'));
    expect(p.system, contains('赋能'));
    expect(p.system, contains('字数说明'));
    expect(p.system, contains('深度思考已开启'));
    expect(p.system, contains('观察'));
    expect(p.user, contains('便利店的门帘有点脏了'));
    expect(p.user, contains('已经说清'));
    for (final phrase in ['综上所述', '赋能', '不容忽视', '为我们敲响了警钟']) {
      expect(BannedPhrases.phrases, contains(phrase));
    }
  });

  test('能解析提纲与成文的约定格式', () {
    const outlineRaw = '''
标题：再看看
已说清：
- 会开了很久
点到可展开：
- 结论还是再看看
结构：
- 用开会时长起笔
说明：现有材料偏紧
素材是否足够：否
''';
    final outline = parseOutline(outlineRaw);
    expect(outline.proposedTitle, '再看看');
    expect(outline.alreadyClear, contains('会开了很久'));
    expect(outline.materialSufficient, isFalse);

    const articleRaw = '''
标题：再看看

正文：
会开了很久，结论还是再看看。

字数说明：展开部分材料不够，没有写到目标字数。
''';
    final article = parseTitledArticle(articleRaw);
    expect(article.title, '再看看');
    expect(article.body, contains('会开了很久'));
    expect(article.note, contains('材料不够'));
  });

  test('自定义成文提示词会保留用户正文并附上本次设置', () {
    final p = PromptLibrary.compose(
      transcript: '便利店的门帘有点脏了。',
      options: options,
      customSystem: '你只根据口述写，不要编造。',
    );
    expect(p.system, contains('你只根据口述写，不要编造。'));
    expect(p.system, contains('2000'));
    expect(p.system, contains('字数说明'));
    expect(p.user, contains('便利店的门帘有点脏了'));
  });
}
