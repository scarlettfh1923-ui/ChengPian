import 'package:chengpian/core/utils/word_count.dart';
import 'package:chengpian/models/article_outline.dart';
import 'package:chengpian/models/compose_options.dart';

enum DraftStatus { recording, recorded, transcribed, completed, published }

extension DraftStatusLabel on DraftStatus {
  String get label => switch (this) {
        DraftStatus.recording => '录音中',
        DraftStatus.recorded => '待转写',
        DraftStatus.transcribed => '待成文',
        DraftStatus.completed => '已完成',
        DraftStatus.published => '已发布',
      };
}

enum DraftFilter { all, recording, transcribed, pending, completed, published }

extension DraftFilterLabel on DraftFilter {
  String get label => switch (this) {
        DraftFilter.all => '全部',
        DraftFilter.recording => '录音中',
        DraftFilter.transcribed => '已转写',
        DraftFilter.pending => '待成文',
        DraftFilter.completed => '已完成',
        DraftFilter.published => '已发布',
      };

  bool matches(Draft draft) {
    switch (this) {
      case DraftFilter.all:
        return true;
      case DraftFilter.recording:
        return draft.status == DraftStatus.recording ||
            draft.status == DraftStatus.recorded;
      case DraftFilter.transcribed:
        return draft.transcript.trim().isNotEmpty;
      case DraftFilter.pending:
        return draft.status == DraftStatus.transcribed;
      case DraftFilter.completed:
        return draft.status == DraftStatus.completed;
      case DraftFilter.published:
        return draft.status == DraftStatus.published;
    }
  }
}

class Draft {
  const Draft({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    this.audioPath,
    this.transcript = '',
    this.body = '',
    this.status = DraftStatus.transcribed,
    this.options = const ComposeOptions(),
    this.isSampleTranscript = false,
    this.outline,
    this.outlineConfirmed = false,
  });

  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? audioPath;
  final String transcript;
  final String body;
  final DraftStatus status;
  final ComposeOptions options;
  final bool isSampleTranscript;
  final ArticleOutline? outline;
  final bool outlineConfirmed;

  String get displayTitle {
    final t = title.trim();
    if (t.isNotEmpty) return t;
    return '未命名文稿';
  }

  int get wordCount {
    final source = body.trim().isNotEmpty ? body : transcript;
    return countWords(source);
  }

  int get bodyWordCount => countWords(body);

  bool get isUnfinished =>
      status == DraftStatus.recording ||
      status == DraftStatus.recorded ||
      status == DraftStatus.transcribed;

  Draft copyWith({
    String? title,
    DateTime? updatedAt,
    String? audioPath,
    bool clearAudio = false,
    String? transcript,
    String? body,
    DraftStatus? status,
    ComposeOptions? options,
    bool? isSampleTranscript,
    ArticleOutline? outline,
    bool clearOutline = false,
    bool? outlineConfirmed,
  }) {
    return Draft(
      id: id,
      title: title ?? this.title,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      audioPath: clearAudio ? null : (audioPath ?? this.audioPath),
      transcript: transcript ?? this.transcript,
      body: body ?? this.body,
      status: status ?? this.status,
      options: options ?? this.options,
      isSampleTranscript: isSampleTranscript ?? this.isSampleTranscript,
      outline: clearOutline ? null : (outline ?? this.outline),
      outlineConfirmed: outlineConfirmed ?? this.outlineConfirmed,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'audioPath': audioPath,
        'transcript': transcript,
        'body': body,
        'status': status.name,
        'options': options.toJson(),
        'isSampleTranscript': isSampleTranscript,
        'outline': outline?.toJson(),
        'outlineConfirmed': outlineConfirmed,
      };

  factory Draft.fromJson(Map<String, dynamic> json) {
    DraftStatus status = DraftStatus.transcribed;
    for (final v in DraftStatus.values) {
      if (v.name == json['status']) status = v;
    }
    return Draft(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      audioPath: json['audioPath'] as String?,
      transcript: json['transcript'] as String? ?? '',
      body: json['body'] as String? ?? '',
      status: status,
      options: ComposeOptions.fromJson(
        (json['options'] as Map?)?.cast<String, dynamic>(),
      ),
      isSampleTranscript: json['isSampleTranscript'] as bool? ?? false,
      outline: json['outline'] is Map
          ? ArticleOutline.fromJson((json['outline'] as Map).cast<String, dynamic>())
          : null,
      outlineConfirmed: json['outlineConfirmed'] as bool? ?? false,
    );
  }
}
