/// 目标字数的快捷档。界面以具体数字为准，档位只是快捷映射。
enum ArticleLength { concise, standard, expanded }

enum VoiceTone { colloquial, formal }

enum ArticleStyle { essay, commentary, observation, diary, argument }

extension VoiceToneLabel on VoiceTone {
  String get label => switch (this) {
        VoiceTone.colloquial => '保留口语感',
        VoiceTone.formal => '更书面化',
      };
}

extension ArticleLengthLabel on ArticleLength {
  String get label => switch (this) {
        ArticleLength.concise => '简洁',
        ArticleLength.standard => '标准',
        ArticleLength.expanded => '扩展',
      };

  int get targetWords => switch (this) {
        ArticleLength.concise => 800,
        ArticleLength.standard => 1500,
        ArticleLength.expanded => 2000,
      };
}

extension ArticleStyleLabel on ArticleStyle {
  String get label => switch (this) {
        ArticleStyle.essay => '随笔',
        ArticleStyle.commentary => '评论',
        ArticleStyle.observation => '观察',
        ArticleStyle.diary => '日记',
        ArticleStyle.argument => '议论',
      };
}

class ComposeOptions {
  const ComposeOptions({
    this.tone = VoiceTone.colloquial,
    this.length = ArticleLength.standard,
    this.targetWordCount = 1500,
    this.style = ArticleStyle.essay,
    this.keepFirstPerson = true,
    this.emphasizeVoice = true,
    this.deepThinking = false,
    this.temperature = 0.7,
  });

  static const presetWordCounts = [800, 1500, 2000];

  final VoiceTone tone;
  final ArticleLength length;
  final int targetWordCount;
  final ArticleStyle style;
  final bool keepFirstPerson;
  final bool emphasizeVoice;
  final bool deepThinking;
  final double temperature;

  /// 深度思考开启时，温度由调用方忽略，不再采用用户滑条值。
  double get effectiveTemperature => deepThinking ? 0.5 : temperature.clamp(0, 2);

  int get clampedTarget => targetWordCount.clamp(200, 8000);

  bool get isCustomTarget => !presetWordCounts.contains(targetWordCount);

  ComposeOptions copyWith({
    VoiceTone? tone,
    ArticleLength? length,
    int? targetWordCount,
    ArticleStyle? style,
    bool? keepFirstPerson,
    bool? emphasizeVoice,
    bool? deepThinking,
    double? temperature,
  }) {
    var nextLength = length ?? this.length;
    var nextTarget = targetWordCount ?? this.targetWordCount;
    if (length != null && targetWordCount == null) {
      nextTarget = length.targetWords;
    } else if (targetWordCount != null && length == null) {
      nextLength = lengthForTarget(targetWordCount);
    }
    return ComposeOptions(
      tone: tone ?? this.tone,
      length: nextLength,
      targetWordCount: nextTarget.clamp(200, 8000),
      style: style ?? this.style,
      keepFirstPerson: keepFirstPerson ?? this.keepFirstPerson,
      emphasizeVoice: emphasizeVoice ?? this.emphasizeVoice,
      deepThinking: deepThinking ?? this.deepThinking,
      temperature: temperature ?? this.temperature,
    );
  }

  /// 自定义字数时，仍把它归到最接近的档，方便偏好存储；界面以数字为准。
  static ArticleLength lengthForTarget(int words) {
    if (words <= 1150) return ArticleLength.concise;
    if (words <= 1750) return ArticleLength.standard;
    return ArticleLength.expanded;
  }

  Map<String, dynamic> toJson() => {
        'tone': tone.name,
        'length': length.name,
        'targetWordCount': targetWordCount,
        'style': style.name,
        'keepFirstPerson': keepFirstPerson,
        'emphasizeVoice': emphasizeVoice,
        'deepThinking': deepThinking,
        'temperature': temperature,
      };

  factory ComposeOptions.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ComposeOptions();
    VoiceTone tone = VoiceTone.colloquial;
    ArticleLength length = ArticleLength.standard;
    ArticleStyle style = ArticleStyle.essay;
    for (final v in VoiceTone.values) {
      if (v.name == json['tone']) tone = v;
    }
    for (final v in ArticleLength.values) {
      if (v.name == json['length']) length = v;
    }
    for (final v in ArticleStyle.values) {
      if (v.name == json['style']) style = v;
    }
    final rawTarget = json['targetWordCount'];
    final target = (rawTarget is num)
        ? rawTarget.toInt()
        : length.targetWords;
    return ComposeOptions(
      tone: tone,
      length: length,
      targetWordCount: target.clamp(200, 8000),
      style: style,
      keepFirstPerson: json['keepFirstPerson'] as bool? ?? true,
      emphasizeVoice: json['emphasizeVoice'] as bool? ?? true,
      deepThinking: json['deepThinking'] as bool? ?? false,
      temperature: (json['temperature'] as num?)?.toDouble() ?? 0.7,
    );
  }
}
