import 'dart:async';

import 'package:chengpian/app/actions.dart';
import 'package:chengpian/app/providers.dart';
import 'package:chengpian/core/theme/app_colors.dart';
import 'package:chengpian/core/theme/app_theme.dart';
import 'package:chengpian/core/utils/expansion_plan.dart';
import 'package:chengpian/core/utils/time_label.dart';
import 'package:chengpian/core/utils/word_count.dart';
import 'package:chengpian/features/compose/generate_settings.dart';
import 'package:chengpian/features/compose/outline_editor.dart';
import 'package:chengpian/models/article_outline.dart';
import 'package:chengpian/models/draft.dart';
import 'package:chengpian/services/export_service.dart';
import 'package:chengpian/services/recording_service.dart';
import 'package:chengpian/widgets/app_icons.dart';
import 'package:chengpian/widgets/empty_hint.dart';
import 'package:chengpian/widgets/hairline.dart';
import 'package:chengpian/widgets/manuscript_paper.dart';
import 'package:chengpian/widgets/quiet_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

class ComposePage extends ConsumerStatefulWidget {
  const ComposePage({super.key});

  @override
  ConsumerState<ComposePage> createState() => _ComposePageState();
}

class _ComposePageState extends ConsumerState<ComposePage> {
  final _title = TextEditingController();
  final _transcript = TextEditingController();
  final _body = TextEditingController();
  Timer? _saveTimer;
  String? _boundId;
  bool _showTranscript = true;
  bool _showSettings = false;
  int _outlineRevision = 0;

  @override
  void dispose() {
    _saveTimer?.cancel();
    _title.dispose();
    _transcript.dispose();
    _body.dispose();
    super.dispose();
  }

  void _bind(Draft draft) {
    if (_boundId == draft.id) return;
    _boundId = draft.id;
    _title.text = draft.title;
    _transcript.text = draft.transcript;
    _body.text = draft.body;
    _showTranscript = draft.body.trim().isEmpty;
    _showSettings = draft.body.trim().isEmpty;
  }

  void _scheduleSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 800), _flushSave);
  }

  Future<void> _flushSave() async {
    final draft = ref.read(currentDraftProvider);
    if (draft == null) return;
    var next = draft.copyWith(
      title: _title.text,
      transcript: _transcript.text,
      body: _body.text,
      updatedAt: DateTime.now(),
    );
    if (_body.text.trim().isNotEmpty &&
        (next.status == DraftStatus.transcribed || next.status == DraftStatus.recorded)) {
      next = next.copyWith(status: DraftStatus.completed);
    }
    await ref.read(draftListProvider.notifier).upsert(next);
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(currentDraftProvider);
    final phase = ref.watch(recordPhaseProvider);
    final elapsed = ref.watch(recordingClockProvider);
    final busy = ref.watch(busyMessageProvider);
    final top = MediaQuery.paddingOf(context).top;

    if (draft != null) {
      _bind(draft);
    } else {
      _boundId = null;
    }

    if (draft == null) {
      return ColoredBox(
        color: AppColors.paper,
        child: Padding(
          padding: EdgeInsets.fromLTRB(24, top + 28, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const EmptyHint(title: '还没有打开的文稿', detail: '可以从这里开始录音，或先开一篇空白稿。'),
              QuietButton(
                label: '开始录音',
                accent: true,
                onTap: () => startNewRecording(ref, context),
                leading: const LineIcon(LineIconKind.mic, size: 18, color: AppColors.cinnabar),
              ),
              const SizedBox(height: 16),
              TextAction('新建空白文稿', onTap: () => createBlankAndOpen(ref)),
            ],
          ),
        ),
      );
    }

    final srcWords = transcriptWordsOf(_transcript.text);
    final target = draft.options.clampedTarget;
    final plan = planFor(transcriptWords: srcWords, targetWords: target);
    final thin = plan == ExpansionPlan.needMoreMaterial;
    final needOutline = plan != ExpansionPlan.direct;
    final transcriptMeta = srcWords == 0 ? '暂无转写' : '${formatCount(srcWords)} 字';

    return ColoredBox(
      color: AppColors.paper,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(24, top + 16, 24, 24),
              children: [
                if (phase != RecordPhase.idle) ...[
                  _RecordingBar(
                    phase: phase,
                    elapsed: elapsed,
                    appending: ref.watch(appendRecordingProvider),
                    onPause: () => pauseCurrentRecording(ref),
                    onResume: () => resumeCurrentRecording(ref),
                    onStop: () => stopRecordingAndTranscribe(ref, context),
                  ),
                  const SizedBox(height: 16),
                ],
                if (busy != null) ...[
                  Text(busy, style: const TextStyle(fontSize: 13, color: AppColors.moss)),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: _title,
                  style: const TextStyle(
                    fontFamily: AppTheme.wenKai,
                    fontSize: 24,
                    height: 1.4,
                    color: AppColors.ink,
                  ),
                  decoration: const InputDecoration(hintText: '标题'),
                  onChanged: (_) => _scheduleSave(),
                ),
                const SizedBox(height: 16),
                const Hairline(),
                _FoldRow(
                  title: '转写文本',
                  summary: transcriptMeta,
                  expanded: _showTranscript,
                  onToggle: () => setState(() => _showTranscript = !_showTranscript),
                ),
                if (_showTranscript) ...[
                  if (draft.isSampleTranscript)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8, top: 8),
                      child: Text(
                        '当前转写含示例文字。接入转写服务后，会换成录音原文。',
                        style: TextStyle(fontSize: 12, height: 1.5, color: AppColors.inkMuted),
                      ),
                    ),
                  TextField(
                    controller: _transcript,
                    minLines: 4,
                    maxLines: 12,
                    style: const TextStyle(fontSize: 15, height: 1.7, color: AppColors.ink),
                    decoration: const InputDecoration(hintText: '录音转写会出现在这里，也可以直接写。'),
                    onChanged: (_) => _scheduleSave(),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 8),
                    child: Row(
                      children: [
                        TextAction('补录', onTap: () => startAppendRecording(ref, context)),
                        if (draft.audioPath != null && draft.transcript.trim().isEmpty) ...[
                          const SizedBox(width: 16),
                          TextAction('开始转写', onTap: () => transcribeCurrentDraft(ref, context)),
                        ],
                      ],
                    ),
                  ),
                ],
                const Hairline(),
                _FoldRow(
                  title: '目标字数',
                  summary: '${formatCount(target)} 字',
                  expanded: _showSettings,
                  onToggle: () => setState(() => _showSettings = !_showSettings),
                ),
                if (_showSettings) ...[
                  const SizedBox(height: 8),
                  GenerateSettingsPanel(
                    options: draft.options,
                    onChanged: (options) async {
                      await ref.read(draftListProvider.notifier).upsert(
                            draft.copyWith(options: options, updatedAt: DateTime.now()),
                          );
                    },
                  ),
                  const SizedBox(height: 8),
                ],
                const Hairline(),
                Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 12),
                  child: Text(
                    _planLine(srcWords, target, plan),
                    style: const TextStyle(fontSize: 13, height: 1.55, color: AppColors.inkMuted),
                  ),
                ),
                if (thin) ...[
                  const Text(
                    '现有口述要支撑这个目标字数，会明显不够。可以先补录，把还没说完的例子或转折补上，或把目标字数调低。不要硬凑。',
                    style: TextStyle(fontSize: 13, height: 1.6, color: AppColors.clay),
                  ),
                  const SizedBox(height: 8),
                  TextAction('补录', onTap: () => startAppendRecording(ref, context)),
                  const SizedBox(height: 12),
                ],
                if (draft.outline != null) ...[
                  OutlineEditor(
                    outline: draft.outline!,
                    revision: _outlineRevision,
                    onChanged: (outline) => _saveOutline(draft, outline),
                    onCompose: () => _compose(fromOutline: true),
                    onRebuild: () => _buildOutline(),
                  ),
                  const SizedBox(height: 20),
                ] else ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: QuietButton(
                      label: needOutline ? '先拟提纲' : '成文',
                      filled: true,
                      onTap: () {
                        if (needOutline) {
                          _buildOutline();
                        } else {
                          _compose(fromOutline: false);
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
                ManuscriptPaper(
                  lineHeight: 18 * 1.9,
                  padLeft: 0,
                  child: TextField(
                    controller: _body,
                    minLines: 14,
                    maxLines: null,
                    style: const TextStyle(
                      fontFamily: AppTheme.wenKai,
                      fontSize: 18,
                      height: 1.9,
                      color: AppColors.ink,
                    ),
                    decoration: const InputDecoration(hintText: '从这里写下去，或先录音、再成文。'),
                    onChanged: (_) => _scheduleSave(),
                  ),
                ),
              ],
            ),
          ),
          const Hairline(),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 10, 24, 10),
            child: Row(
              children: [
                Text(
                  '已写 ${formatCount(countWords(_body.text))} 字',
                  style: const TextStyle(fontSize: 12, color: AppColors.inkMuted),
                ),
                const SizedBox(width: 16),
                Text(
                  '目标 ${formatCount(target)} 字',
                  style: const TextStyle(fontSize: 12, color: AppColors.inkMuted),
                ),
                const Spacer(),
                TextAction('复制', onTap: () {
                  final text = ExportService.toPlain(
                    draft.copyWith(title: _title.text, body: _body.text, transcript: _transcript.text),
                  );
                  copyText(context, text);
                }),
                const SizedBox(width: 12),
                TextAction('导出', onTap: () => _export(draft, markdown: true)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _planLine(int src, int target, ExpansionPlan plan) {
    switch (plan) {
      case ExpansionPlan.direct:
        return '转写 $src 字，目标 $target 字。可以直接成文。';
      case ExpansionPlan.outlineFirst:
        return '转写 $src 字，目标 $target 字。会先拟一份可改的提纲，确认后再成文。';
      case ExpansionPlan.needMoreMaterial:
        return '转写 $src 字，目标 $target 字。素材偏紧，建议补录或调低目标。';
    }
  }

  Future<void> _saveOutline(Draft draft, ArticleOutline outline) async {
    await ref.read(draftListProvider.notifier).upsert(
          draft.copyWith(outline: outline, outlineConfirmed: false, updatedAt: DateTime.now()),
        );
  }

  Future<void> _buildOutline() async {
    await _flushSave();
    if (!mounted) return;
    final draft = ref.read(currentDraftProvider);
    if (draft == null) return;
    if (draft.transcript.trim().isEmpty) {
      showQuietSnack(context, '还没有转写文本，可以先录音，或把要说的话写在转写栏里。');
      return;
    }
    ref.read(busyMessageProvider.notifier).set('正在整理提纲…');
    try {
      final service = await resolveCompositionService(ref, deepThinking: draft.options.deepThinking);
      final outline = await service.buildOutline(
        transcript: draft.transcript,
        options: draft.options,
        currentTitle: draft.title,
      );
      await ref.read(draftListProvider.notifier).upsert(
            draft.copyWith(outline: outline, outlineConfirmed: false, updatedAt: DateTime.now()),
          );
      if (mounted) {
        setState(() {
          _outlineRevision++;
          _showSettings = false;
          _showTranscript = false;
        });
      }
    } catch (e) {
      if (mounted) showQuietSnack(context, '提纲没有拟成：$e');
    } finally {
      ref.read(busyMessageProvider.notifier).set(null);
    }
  }

  Future<void> _compose({required bool fromOutline}) async {
    await _flushSave();
    if (!mounted) return;
    final draft = ref.read(currentDraftProvider);
    if (draft == null) return;
    if (draft.transcript.trim().isEmpty) {
      showQuietSnack(context, '还没有转写文本，可以先录音，或把要说的话写在转写栏里。');
      return;
    }
    if (fromOutline && draft.outline == null) {
      await _buildOutline();
      return;
    }
    ref.read(busyMessageProvider.notifier).set('正在成文…');
    try {
      final service = await resolveCompositionService(ref, deepThinking: draft.options.deepThinking);
      final result = await service.compose(
        transcript: draft.transcript,
        options: draft.options,
        currentTitle: _title.text,
        outline: fromOutline ? draft.outline : draft.outline,
      );
      if (result.body.trim().isEmpty && (result.message ?? '').isNotEmpty) {
        if (mounted) showQuietSnack(context, result.message!);
        return;
      }
      final title = _title.text.trim().isEmpty ? result.title : _title.text;
      final next = draft.copyWith(
        title: title,
        body: result.body,
        status: DraftStatus.completed,
        outlineConfirmed: fromOutline,
        updatedAt: DateTime.now(),
      );
      await ref.read(draftListProvider.notifier).upsert(next);
      _title.text = next.title;
      _body.text = next.body;
      if (mounted) {
        setState(() {
          _showTranscript = false;
          _showSettings = false;
        });
        if (result.message != null) showQuietSnack(context, result.message!);
      }
    } catch (e) {
      if (mounted) showQuietSnack(context, '成文没有完成：$e');
    } finally {
      ref.read(busyMessageProvider.notifier).set(null);
    }
  }

  Future<void> _export(Draft draft, {required bool markdown}) async {
    await _flushSave();
    final latest = ref.read(currentDraftProvider) ?? draft;
    final doc = ExportService.document(latest, markdown: markdown);
    try {
      await SharePlus.instance.share(ShareParams(text: doc.content, subject: doc.filename));
    } catch (_) {
      if (mounted) {
        await copyText(context, doc.content);
      }
    }
  }
}

class _FoldRow extends StatelessWidget {
  const _FoldRow({
    required this.title,
    required this.summary,
    required this.expanded,
    required this.onToggle,
  });

  final String title;
  final String summary;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onToggle,
      overlayColor: WidgetStateProperty.all(AppColors.ink.withValues(alpha: 0.04)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 15, height: 1.3, color: AppColors.ink)),
                  const SizedBox(height: 4),
                  Text(summary, style: const TextStyle(fontSize: 12.5, height: 1.3, color: AppColors.inkMuted)),
                ],
              ),
            ),
            RotatedBox(
              quarterTurns: expanded ? 3 : 2,
              child: const LineIcon(LineIconKind.chevron, size: 16, color: AppColors.inkFaint, stroke: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecordingBar extends StatelessWidget {
  const _RecordingBar({
    required this.phase,
    required this.elapsed,
    required this.appending,
    required this.onPause,
    required this.onResume,
    required this.onStop,
  });

  final RecordPhase phase;
  final Duration elapsed;
  final bool appending;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final recording = phase == RecordPhase.recording;
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.hairline),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: recording ? AppColors.cinnabar : AppColors.inkMuted,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '${appending ? (recording ? '补录中' : '补录已暂停') : (recording ? '录音中' : '已暂停')}  ${formatDuration(elapsed)}',
            style: const TextStyle(fontSize: 14, color: AppColors.ink),
          ),
          const Spacer(),
          TextAction(recording ? '暂停' : '继续', onTap: recording ? onPause : onResume),
          const SizedBox(width: 12),
          TextAction('结束', onTap: onStop),
        ],
      ),
    );
  }
}
