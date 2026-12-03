import 'dart:async';

import 'package:chengpian/models/app_settings.dart';
import 'package:chengpian/models/compose_options.dart';
import 'package:chengpian/models/draft.dart';
import 'package:chengpian/services/audio_import_service.dart';
import 'package:chengpian/services/composition_service.dart';
import 'package:chengpian/services/endpoint_policy.dart';
import 'package:chengpian/services/draft_repository.dart';
import 'package:chengpian/services/notion_service.dart';
import 'package:chengpian/services/permission_service.dart';
import 'package:chengpian/services/recording_service.dart';
import 'package:chengpian/services/settings_repository.dart';
import 'package:chengpian/services/transcription_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

/// Riverpod：编译期安全，按 feature 拆分后便于测试，后续替换 API / 本地仓库时注入路径清晰。
final draftRepositoryProvider = Provider<DraftRepository>((ref) {
  return HiveDraftRepository();
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository();
});

final transcriptionServiceProvider = Provider<TranscriptionService>((ref) {
  return const MockTranscriptionService();
});

final notionServiceProvider = Provider<NotionService>((ref) {
  return const MockNotionService();
});

final permissionServiceProvider = Provider<PermissionService>((ref) {
  return PermissionService();
});

final recordingServiceProvider = Provider<RecordingService>((ref) {
  final service = RecordingService();
  ref.onDispose(service.dispose);
  return service;
});

final audioImportServiceProvider = Provider<AudioImportService>((ref) {
  return AudioImportService();
});

final draftListProvider = AsyncNotifierProvider<DraftListNotifier, List<Draft>>(
  DraftListNotifier.new,
);

class DraftListNotifier extends AsyncNotifier<List<Draft>> {
  @override
  Future<List<Draft>> build() {
    return ref.read(draftRepositoryProvider).loadAll();
  }

  Future<void> refresh() async {
    state = AsyncData(await ref.read(draftRepositoryProvider).loadAll());
  }

  Future<void> upsert(Draft draft) async {
    await ref.read(draftRepositoryProvider).save(draft);
    await refresh();
  }

  Future<void> delete(String id) async {
    await ref.read(draftRepositoryProvider).delete(id);
    final current = ref.read(currentDraftIdProvider);
    if (current == id) {
      ref.read(currentDraftIdProvider.notifier).state = null;
    }
    await refresh();
  }
}

final currentDraftIdProvider = NotifierProvider<CurrentDraftId, String?>(CurrentDraftId.new);

class CurrentDraftId extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? id) => state = id;
}

final shellTabProvider = NotifierProvider<ShellTab, int>(ShellTab.new);

class ShellTab extends Notifier<int> {
  @override
  int build() => 0;

  void set(int index) => state = index.clamp(0, 3);
}

final currentDraftProvider = Provider<Draft?>((ref) {
  final id = ref.watch(currentDraftIdProvider);
  if (id == null) return null;
  final list = ref.watch(draftListProvider).value ?? const <Draft>[];
  for (final d in list) {
    if (d.id == id) return d;
  }
  return null;
});

final settingsProvider = AsyncNotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

class SettingsNotifier extends AsyncNotifier<AppSettings> {
  @override
  Future<AppSettings> build() {
    return ref.read(settingsRepositoryProvider).load();
  }

  Future<void> save(AppSettings settings) async {
    await ref.read(settingsRepositoryProvider).savePrefs(settings);
    state = AsyncData(await ref.read(settingsRepositoryProvider).load());
  }

  Future<void> saveSecrets({String? apiKey, String? notionToken}) async {
    final repo = ref.read(settingsRepositoryProvider);
    if (apiKey != null) await repo.writeApiKey(apiKey);
    if (notionToken != null) await repo.writeNotionToken(notionToken);
    state = AsyncData(await repo.load());
  }
}

final compositionServiceProvider = Provider<CompositionService>((ref) {
  return DefaultCompositionService();
});

Future<CompositionService> resolveCompositionService(
  WidgetRef ref, {
  bool deepThinking = false,
}) async {
  final settings = await ref.read(settingsProvider.future);
  if (!settings.hasRemoteEndpoint) {
    return ref.read(compositionServiceProvider);
  }
  final key = await ref.read(settingsRepositoryProvider).readApiKey();
  if (key == null || key.isEmpty) {
    return ref.read(compositionServiceProvider);
  }
  final model = EndpointPolicy.resolveModelForSettings(settings, deepThinking: deepThinking);
  return RemoteCompositionService(
    baseUrl: EndpointPolicy.effectiveBaseUrl(settings.baseUrl),
    apiKey: key,
    model: model,
    timeoutSeconds: settings.timeoutSeconds,
    customComposePrompt: settings.customComposePrompt,
    customOutlinePrompt: settings.customOutlinePrompt,
  );
}

const _uuid = Uuid();

Draft newBlankDraft(ComposeOptions defaults) {
  final now = DateTime.now();
  return Draft(
    id: _uuid.v4(),
    title: '',
    createdAt: now,
    updatedAt: now,
    status: DraftStatus.transcribed,
    options: defaults,
  );
}

Draft newAudioDraft(ComposeOptions defaults, {required String audioPath, required DraftStatus status}) {
  final now = DateTime.now();
  return Draft(
    id: _uuid.v4(),
    title: '',
    createdAt: now,
    updatedAt: now,
    audioPath: audioPath,
    status: status,
    options: defaults,
  );
}

class RecordingClock extends Notifier<Duration> {
  Timer? _timer;
  DateTime? _startedAt;
  Duration _accumulated = Duration.zero;

  @override
  Duration build() {
    ref.onDispose(() => _timer?.cancel());
    return Duration.zero;
  }

  void startFresh() {
    _timer?.cancel();
    _accumulated = Duration.zero;
    _startedAt = DateTime.now();
    state = Duration.zero;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void resume() {
    _timer?.cancel();
    _startedAt = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    _tick();
  }

  void pause() {
    _tick();
    _timer?.cancel();
    if (_startedAt != null) {
      _accumulated += DateTime.now().difference(_startedAt!);
      _startedAt = null;
    }
  }

  void reset() {
    _timer?.cancel();
    _startedAt = null;
    _accumulated = Duration.zero;
    state = Duration.zero;
  }

  void _tick() {
    var d = _accumulated;
    if (_startedAt != null) {
      d += DateTime.now().difference(_startedAt!);
    }
    state = d;
  }
}

final recordingClockProvider = NotifierProvider<RecordingClock, Duration>(RecordingClock.new);

final recordPhaseProvider = NotifierProvider<RecordPhaseNotifier, RecordPhase>(
  RecordPhaseNotifier.new,
);

class RecordPhaseNotifier extends Notifier<RecordPhase> {
  @override
  RecordPhase build() => RecordPhase.idle;

  void set(RecordPhase phase) => state = phase;
}

String formatDuration(Duration d) {
  final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  final h = d.inHours;
  if (h > 0) {
    return '${h.toString().padLeft(2, '0')}:$m:$s';
  }
  return '$m:$s';
}


final appendRecordingProvider = NotifierProvider<AppendRecordingFlag, bool>(
  AppendRecordingFlag.new,
);

class AppendRecordingFlag extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

final busyMessageProvider = NotifierProvider<BusyMessage, String?>(BusyMessage.new);

class BusyMessage extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? value) => state = value;
}
