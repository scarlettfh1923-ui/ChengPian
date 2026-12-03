import 'package:chengpian/models/compose_options.dart';

enum ExportFormat { markdown, plain }

extension ExportFormatLabel on ExportFormat {
  String get label => switch (this) {
        ExportFormat.markdown => 'Markdown',
        ExportFormat.plain => '纯文本',
      };
}

class AppSettings {
  const AppSettings({
    this.transcriptionModel = 'whisper-1',
    this.compositionModel = 'deepseek-chat',
    this.baseUrl = '',
    this.timeoutSeconds = 60,
    this.defaults = const ComposeOptions(),
    this.defaultExport = ExportFormat.markdown,
    this.notionDatabaseId = '',
    this.notionLastSyncLabel = '尚未同步',
    this.hasApiKey = false,
    this.hasNotionToken = false,
  });

  final String transcriptionModel;
  final String compositionModel;
  final String baseUrl;
  final int timeoutSeconds;
  final ComposeOptions defaults;
  final ExportFormat defaultExport;
  final String notionDatabaseId;
  final String notionLastSyncLabel;
  final bool hasApiKey;
  final bool hasNotionToken;

  bool get hasRemoteEndpoint =>
      hasApiKey && baseUrl.trim().isNotEmpty && compositionModel.trim().isNotEmpty;

  AppSettings copyWith({
    String? transcriptionModel,
    String? compositionModel,
    String? baseUrl,
    int? timeoutSeconds,
    ComposeOptions? defaults,
    ExportFormat? defaultExport,
    String? notionDatabaseId,
    String? notionLastSyncLabel,
    bool? hasApiKey,
    bool? hasNotionToken,
  }) {
    return AppSettings(
      transcriptionModel: transcriptionModel ?? this.transcriptionModel,
      compositionModel: compositionModel ?? this.compositionModel,
      baseUrl: baseUrl ?? this.baseUrl,
      timeoutSeconds: timeoutSeconds ?? this.timeoutSeconds,
      defaults: defaults ?? this.defaults,
      defaultExport: defaultExport ?? this.defaultExport,
      notionDatabaseId: notionDatabaseId ?? this.notionDatabaseId,
      notionLastSyncLabel: notionLastSyncLabel ?? this.notionLastSyncLabel,
      hasApiKey: hasApiKey ?? this.hasApiKey,
      hasNotionToken: hasNotionToken ?? this.hasNotionToken,
    );
  }
}
