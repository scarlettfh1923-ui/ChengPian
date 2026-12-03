import 'package:chengpian/app/providers.dart';
import 'package:chengpian/core/theme/app_colors.dart';
import 'package:chengpian/models/app_settings.dart';
import 'package:chengpian/models/draft.dart';
import 'package:chengpian/services/permission_service.dart';
import 'package:chengpian/services/recording_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

Future<void> openDraft(WidgetRef ref, String id) async {
  ref.read(currentDraftIdProvider.notifier).set(id);
  ref.read(shellTabProvider.notifier).set(2);
}

Future<AppSettings> _defaults(WidgetRef ref) {
  return ref.read(settingsProvider.future);
}

Future<void> createBlankAndOpen(WidgetRef ref) async {
  final settings = await _defaults(ref);
  final draft = newBlankDraft(settings.defaults);
  await ref.read(draftListProvider.notifier).upsert(draft);
  await openDraft(ref, draft.id);
}

Future<void> startNewRecording(WidgetRef ref, BuildContext context) async {
  final ok = await ensureMic(ref, context);
  if (!ok) return;
  final settings = await _defaults(ref);
  final service = ref.read(recordingServiceProvider);
  try {
    final path = await service.start();
    final draft = newAudioDraft(
      settings.defaults,
      audioPath: path,
      status: DraftStatus.recording,
    );
    await ref.read(draftListProvider.notifier).upsert(draft);
    ref.read(recordPhaseProvider.notifier).set(RecordPhase.recording);
    ref.read(recordingClockProvider.notifier).startFresh();
    await openDraft(ref, draft.id);
  } catch (e) {
    if (context.mounted) {
      showQuietSnack(context, '没能开始录音：$e');
    }
  }
}

Future<void> importAudioAndOpen(WidgetRef ref, BuildContext context) async {
  try {
    final path = await ref.read(audioImportServiceProvider).pickAndCopy();
    if (path == null) return;
    final settings = await _defaults(ref);
    final draft = newAudioDraft(
      settings.defaults,
      audioPath: path,
      status: DraftStatus.recorded,
    );
    await ref.read(draftListProvider.notifier).upsert(draft);
    await openDraft(ref, draft.id);
    if (context.mounted) {
      showQuietSnack(context, '音频已导入，可以开始转写。');
    }
  } catch (e) {
    if (context.mounted) {
      showQuietSnack(context, '导入没有成功：$e');
    }
  }
}

Future<bool> ensureMic(WidgetRef ref, BuildContext context) async {
  final result = await ref.read(permissionServiceProvider).ensureRecordingPermissions(
        showRationale: (message) => showQuietConfirm(
          context,
          title: '需要麦克风',
          body: message,
          confirm: '继续',
        ),
      );
  if (result == PermissionAsk.granted) return true;
  if (!context.mounted) return false;
  if (result == PermissionAsk.needSettings) {
    final go = await showQuietConfirm(
      context,
      title: '需要到系统设置里打开权限',
      body: '麦克风权限已被关闭。打开应用设置后，打开麦克风（以及通知，若需要后台继续录音）。',
      confirm: '去设置',
    );
    if (go) await openAppSettings();
    return false;
  }
  showQuietSnack(context, '没有麦克风权限，还不能录音。');
  return false;
}

Future<bool> showQuietConfirm(
  BuildContext context, {
  required String title,
  required String body,
  String confirm = '确定',
  String cancel = '取消',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      return Dialog(
        backgroundColor: AppColors.paper,
        elevation: 0,
        shape: const RoundedRectangleBorder(),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 17, height: 1.4, color: AppColors.ink)),
              const SizedBox(height: 10),
              Text(body, style: const TextStyle(fontSize: 14, height: 1.65, color: AppColors.inkMuted)),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: Text(cancel, style: const TextStyle(color: AppColors.inkMuted)),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: Text(confirm, style: const TextStyle(color: AppColors.ink)),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
  return result ?? false;
}

void showQuietSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 88),
    ),
  );
}

Future<void> copyText(BuildContext context, String text) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (context.mounted) showQuietSnack(context, '已复制。');
}

Future<void> pauseCurrentRecording(WidgetRef ref) async {
  await ref.read(recordingServiceProvider).pause();
  ref.read(recordingClockProvider.notifier).pause();
  ref.read(recordPhaseProvider.notifier).set(RecordPhase.paused);
}

Future<void> resumeCurrentRecording(WidgetRef ref) async {
  await ref.read(recordingServiceProvider).resume();
  ref.read(recordingClockProvider.notifier).resume();
  ref.read(recordPhaseProvider.notifier).set(RecordPhase.recording);
}

/// 在当前文稿上继续录音，转写结果追加到已有转写后面。
Future<void> startAppendRecording(WidgetRef ref, BuildContext context) async {
  final draft = ref.read(currentDraftProvider);
  if (draft == null) {
    await startNewRecording(ref, context);
    return;
  }
  if (ref.read(recordPhaseProvider) != RecordPhase.idle) {
    showQuietSnack(context, '正在录音。结束这一段之后，再继续补录。');
    return;
  }
  final ok = await ensureMic(ref, context);
  if (!ok) return;
  try {
    final path = await ref.read(recordingServiceProvider).start();
    ref.read(appendRecordingProvider.notifier).set(true);
    ref.read(recordPhaseProvider.notifier).set(RecordPhase.recording);
    ref.read(recordingClockProvider.notifier).startFresh();
    await ref.read(draftListProvider.notifier).upsert(
          draft.copyWith(
            audioPath: path,
            status: DraftStatus.recording,
            updatedAt: DateTime.now(),
          ),
        );
  } catch (e) {
    ref.read(appendRecordingProvider.notifier).set(false);
    if (context.mounted) showQuietSnack(context, '没能开始补录：$e');
  }
}

Future<void> stopRecordingAndTranscribe(WidgetRef ref, BuildContext context) async {
  final draft = ref.read(currentDraftProvider);
  final append = ref.read(appendRecordingProvider);
  String? path;
  try {
    path = await ref.read(recordingServiceProvider).stop();
  } catch (e) {
    if (context.mounted) showQuietSnack(context, '结束录音时出了问题：$e');
  }
  ref.read(recordPhaseProvider.notifier).set(RecordPhase.idle);
  ref.read(recordingClockProvider.notifier).reset();
  ref.read(appendRecordingProvider.notifier).set(false);
  if (draft == null) return;

  final withAudio = draft.copyWith(
    audioPath: path ?? draft.audioPath,
    status: DraftStatus.recorded,
    updatedAt: DateTime.now(),
  );
  await ref.read(draftListProvider.notifier).upsert(withAudio);

  ref.read(busyMessageProvider.notifier).set(append ? '正在把这一段补进转写…' : '正在转写…');
  try {
    final result = await ref.read(transcriptionServiceProvider).transcribe(path ?? withAudio.audioPath ?? '');
    final latest = ref.read(currentDraftProvider) ?? withAudio;
    String transcript;
    var sample = result.isSample;
    if (append && latest.transcript.trim().isNotEmpty) {
      final addition = result.text.trim();
      transcript = '${latest.transcript.trim()}\n\n$addition';
      // 追加到已有文稿时，整篇不再单独当作「纯示例」。
      sample = latest.isSampleTranscript && result.isSample;
    } else {
      transcript = result.text;
    }
    await ref.read(draftListProvider.notifier).upsert(
          latest.copyWith(
            transcript: transcript,
            status: DraftStatus.transcribed,
            isSampleTranscript: sample,
            updatedAt: DateTime.now(),
            // 转写变了，旧提纲需要重看
            clearOutline: true,
            outlineConfirmed: false,
          ),
        );
    if (context.mounted) {
      showQuietSnack(
        context,
        result.isSample
            ? (append ? '这一段是示例转写，已接在原文后面。可在设置里配置转写服务。' : '当前是示例转写。可在设置里配置转写服务，或直接改这段文字再成文。')
            : (append ? '已把这一段补进转写。' : '转写已写入。'),
      );
    }
  } catch (e) {
    if (context.mounted) showQuietSnack(context, '转写没有完成：$e');
  } finally {
    ref.read(busyMessageProvider.notifier).set(null);
  }
}

Future<void> transcribeCurrentDraft(WidgetRef ref, BuildContext context, {bool append = false}) async {
  final draft = ref.read(currentDraftProvider);
  if (draft == null) return;
  final path = draft.audioPath;
  if (path == null || path.isEmpty) {
    showQuietSnack(context, '这篇还没有音频。可以录音或导入一段声音。');
    return;
  }
  ref.read(busyMessageProvider.notifier).set('正在转写…');
  try {
    final result = await ref.read(transcriptionServiceProvider).transcribe(path);
    final latest = ref.read(currentDraftProvider) ?? draft;
    final text = append && latest.transcript.trim().isNotEmpty
        ? '${latest.transcript.trim()}\n\n${result.text.trim()}'
        : result.text;
    await ref.read(draftListProvider.notifier).upsert(
          latest.copyWith(
            transcript: text,
            status: DraftStatus.transcribed,
            isSampleTranscript: result.isSample,
            updatedAt: DateTime.now(),
            clearOutline: true,
            outlineConfirmed: false,
          ),
        );
    if (context.mounted) {
      showQuietSnack(
        context,
        result.isSample ? '当前是示例转写。可在设置里配置转写服务，或直接改这段文字再成文。' : '转写已写入。',
      );
    }
  } catch (e) {
    if (context.mounted) showQuietSnack(context, '转写没有完成：$e');
  } finally {
    ref.read(busyMessageProvider.notifier).set(null);
  }
}
