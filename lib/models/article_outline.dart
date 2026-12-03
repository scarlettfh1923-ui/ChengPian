/// 可编辑的成文提纲：像编辑台，而不是问答。
class ArticleOutline {
  const ArticleOutline({
    this.proposedTitle = '',
    this.alreadyClear = const [],
    this.canExpand = const [],
    this.structure = const [],
    this.note = '',
    this.materialSufficient = true,
  });

  final String proposedTitle;
  final List<String> alreadyClear;
  final List<String> canExpand;
  final List<String> structure;
  final String note;
  final bool materialSufficient;

  bool get isEmpty =>
      alreadyClear.isEmpty && canExpand.isEmpty && structure.isEmpty && note.isEmpty;

  ArticleOutline copyWith({
    String? proposedTitle,
    List<String>? alreadyClear,
    List<String>? canExpand,
    List<String>? structure,
    String? note,
    bool? materialSufficient,
  }) {
    return ArticleOutline(
      proposedTitle: proposedTitle ?? this.proposedTitle,
      alreadyClear: alreadyClear ?? this.alreadyClear,
      canExpand: canExpand ?? this.canExpand,
      structure: structure ?? this.structure,
      note: note ?? this.note,
      materialSufficient: materialSufficient ?? this.materialSufficient,
    );
  }

  Map<String, dynamic> toJson() => {
        'proposedTitle': proposedTitle,
        'alreadyClear': alreadyClear,
        'canExpand': canExpand,
        'structure': structure,
        'note': note,
        'materialSufficient': materialSufficient,
      };

  factory ArticleOutline.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ArticleOutline();
    List<String> list(dynamic v) =>
        (v is List) ? v.map((e) => e.toString()).toList() : const [];
    return ArticleOutline(
      proposedTitle: json['proposedTitle'] as String? ?? '',
      alreadyClear: list(json['alreadyClear']),
      canExpand: list(json['canExpand']),
      structure: list(json['structure']),
      note: json['note'] as String? ?? '',
      materialSufficient: json['materialSufficient'] as bool? ?? true,
    );
  }

  /// 交给成文模型（或本地整理）时的提纲正文。
  String toBrief() {
    final buf = StringBuffer();
    if (proposedTitle.trim().isNotEmpty) {
      buf.writeln('拟标题：${proposedTitle.trim()}');
    }
    if (alreadyClear.isNotEmpty) {
      buf.writeln('已经说清：');
      for (final l in alreadyClear) {
        if (l.trim().isEmpty) continue;
        buf.writeln('- ${l.trim()}');
      }
    }
    if (canExpand.isNotEmpty) {
      buf.writeln('点到、可以展开：');
      for (final l in canExpand) {
        if (l.trim().isEmpty) continue;
        buf.writeln('- ${l.trim()}');
      }
    }
    if (structure.isNotEmpty) {
      buf.writeln('准备怎样写：');
      for (final l in structure) {
        if (l.trim().isEmpty) continue;
        buf.writeln('- ${l.trim()}');
      }
    }
    if (note.trim().isNotEmpty) {
      buf.writeln('说明：${note.trim()}');
    }
    return buf.toString().trim();
  }
}
