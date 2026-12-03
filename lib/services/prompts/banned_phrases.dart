/// 成文时明确禁止的套话与 AI 腔。提示词与本地自检共用此清单。
abstract final class BannedPhrases {
  static const phrases = <String>[
    '综上所述',
    '总而言之',
    '值得注意的是',
    '值得深思',
    '在今日',
    '在当今社会',
    '当今社会',
    '在这个快节奏的时代',
    '随着社会的发展',
    '不仅仅是',
    '更是',
    '不仅……而且……',
    '赋能',
    '洞察',
    '引领深思',
    '引发了热烈讨论',
    '热烈讨论',
    '无疑',
    '不容忽视',
    '展现出新的篇章',
    '谱写了新的篇章',
    '为我们敲响了警钟',
    '敲响了警钟',
    '让我们一起',
    '发人深省',
    '意义深远',
    '不可否认',
    '在某种程度上',
    '众所周知',
  ];

  /// 写入提示词的禁止清单，便于模型逐条遵守。
  static String get promptBlock {
    final items = phrases.map((e) => '「$e」').join('、');
    return '''至少禁止使用以下套话与句式（出现一句都不合格）：$items。
也不要使用「不仅仅是……更是……」「不仅……而且……」这类对仗式拔高，不要用排比把同一句话换着说法说三遍。''';
  }

  static List<String> foundIn(String text) {
    return phrases.where((p) {
      if (p.contains('……')) return false;
      return text.contains(p);
    }).toList();
  }
}
