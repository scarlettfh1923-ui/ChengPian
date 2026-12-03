import 'dart:convert';

import 'package:chengpian/models/app_settings.dart';
import 'package:chengpian/models/compose_options.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsRepository {
  SettingsRepository({
    this._prefs,
    FlutterSecureStorage? secure,
  })  : _secure = secure ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  static const _keyApi = 'api_key';
  static const _keyNotion = 'notion_token';

  SharedPreferences? _prefs;
  final FlutterSecureStorage _secure;

  Future<SharedPreferences> _ensurePrefs() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<AppSettings> load() async {
    final p = await _ensurePrefs();
    ExportFormat format = ExportFormat.markdown;
    for (final v in ExportFormat.values) {
      if (v.name == p.getString('export_format')) format = v;
    }
    final api = await _secure.read(key: _keyApi);
    final notion = await _secure.read(key: _keyNotion);
    return AppSettings(
      transcriptionModel: p.getString('transcription_model') ?? 'whisper-1',
      compositionModel: p.getString('composition_model') ?? 'deepseek-chat',
      baseUrl: p.getString('base_url') ?? '',
      timeoutSeconds: p.getInt('timeout_seconds') ?? 60,
      defaults: ComposeOptions.fromJson({
        'tone': p.getString('default_tone') ?? 'colloquial',
        'length': p.getString('default_length') ?? 'standard',
        'style': p.getString('default_style') ?? 'essay',
        'keepFirstPerson': p.getBool('default_keep_first_person') ?? true,
        'emphasizeVoice': p.getBool('default_emphasize_voice') ?? true,
        'deepThinking': p.getBool('default_deep_thinking') ?? false,
        'temperature': p.getDouble('default_temperature') ?? 0.7,
        'targetWordCount': p.getInt('default_target_word_count') ?? 1500,
      }),
      defaultExport: format,
      notionDatabaseId: p.getString('notion_database_id') ?? '',
      notionLastSyncLabel: p.getString('notion_last_sync') ?? '尚未同步',
      hasApiKey: (api ?? '').isNotEmpty,
      hasNotionToken: (notion ?? '').isNotEmpty,
      customComposePrompt: p.getString('custom_compose_prompt') ?? '',
      customOutlinePrompt: p.getString('custom_outline_prompt') ?? '',
      availableModels: _readModels(p.getString('available_models')),
    );
  }

  Future<void> savePrefs(AppSettings settings) async {
    final p = await _ensurePrefs();
    await p.setString('transcription_model', settings.transcriptionModel);
    await p.setString('composition_model', settings.compositionModel);
    await p.setString('base_url', settings.baseUrl);
    await p.setInt('timeout_seconds', settings.timeoutSeconds);
    await p.setString('default_tone', settings.defaults.tone.name);
    await p.setString('default_length', settings.defaults.length.name);
    await p.setString('default_style', settings.defaults.style.name);
    await p.setBool('default_keep_first_person', settings.defaults.keepFirstPerson);
    await p.setBool('default_emphasize_voice', settings.defaults.emphasizeVoice);
    await p.setBool('default_deep_thinking', settings.defaults.deepThinking);
    await p.setDouble('default_temperature', settings.defaults.temperature);
    await p.setInt('default_target_word_count', settings.defaults.targetWordCount);
    await p.setString('export_format', settings.defaultExport.name);
    await p.setString('notion_database_id', settings.notionDatabaseId);
    await p.setString('notion_last_sync', settings.notionLastSyncLabel);
    await p.setString('custom_compose_prompt', settings.customComposePrompt);
    await p.setString('custom_outline_prompt', settings.customOutlinePrompt);
    await p.setString('available_models', jsonEncode(settings.availableModels));
  }

  static List<String> _readModels(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const [];
    try {
      final data = jsonDecode(raw);
      if (data is List) {
        return [
          for (final e in data)
            if (e is String && e.trim().isNotEmpty) e.trim(),
        ];
      }
    } catch (_) {}
    return const [];
  }

  Future<String?> readApiKey() => _secure.read(key: _keyApi);
  Future<String?> readNotionToken() => _secure.read(key: _keyNotion);

  Future<void> writeApiKey(String value) async {
    if (value.trim().isEmpty) {
      await _secure.delete(key: _keyApi);
    } else {
      await _secure.write(key: _keyApi, value: value.trim());
    }
  }

  Future<void> writeNotionToken(String value) async {
    if (value.trim().isEmpty) {
      await _secure.delete(key: _keyNotion);
    } else {
      await _secure.write(key: _keyNotion, value: value.trim());
    }
  }
}
