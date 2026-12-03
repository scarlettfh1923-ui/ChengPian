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
    this.customComposePrompt = '',
    this.customOutlinePrompt = '',
    this.availableModels = const [],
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
  final String customComposePrompt;
  final String customOutlinePrompt;
  final List<String> availableModels;

  /// 只要有密钥即可接入；地址为空时按 DeepSeek 官方接口。
  bool get hasRemoteEndpoint => hasApiKey;

  bool get hasCustomComposePrompt => customComposePrompt.trim().isNotEmpty;
  bool get hasCustomOutlinePrompt => customOutlinePrompt.trim().isNotEmpty;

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
    String? customComposePrompt,
    String? customOutlinePrompt,
    List<String>? availableModels,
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
      customComposePrompt: customComposePrompt ?? this.customComposePrompt,
      customOutlinePrompt: customOutlinePrompt ?? this.customOutlinePrompt,
      availableModels: availableModels ?? this.availableModels,
    );
  }
}
