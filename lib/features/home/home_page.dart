import 'package:chengpian/app/actions.dart';
import 'package:chengpian/app/providers.dart';
import 'package:chengpian/core/theme/app_colors.dart';
import 'package:chengpian/core/theme/app_theme.dart';
import 'package:chengpian/core/utils/time_label.dart';
import 'package:chengpian/core/utils/word_count.dart';
import 'package:chengpian/models/draft.dart';
import 'package:chengpian/widgets/app_icons.dart';
import 'package:chengpian/widgets/draft_row.dart';
import 'package:chengpian/widgets/hairline.dart';
import 'package:chengpian/widgets/quiet_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final drafts = ref.watch(draftListProvider).value ?? const <Draft>[];
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final yesterdayStart = todayStart.subtract(const Duration(days: 1));
    final todayDrafts = drafts.where((d) => !d.updatedAt.isBefore(todayStart)).toList();
    final yesterdayDrafts = drafts
        .where((d) => !d.updatedAt.isBefore(yesterdayStart) && d.updatedAt.isBefore(todayStart))
        .toList();
    int wordsOf(List<Draft> list) =>
        list.fold<int>(0, (sum, d) => sum + countWords(d.body.isNotEmpty ? d.body : d.transcript));
    final todayWords = wordsOf(todayDrafts);
    final yesterdayWords = wordsOf(yesterdayDrafts);
    final delta = todayWords - yesterdayWords;
    final unfinished = drafts.where((d) => d.isUnfinished).toList();
    final others = drafts.where((d) => !d.isUnfinished).toList();
    final recent = [...unfinished, ...others].take(6).toList();
    final top = MediaQuery.paddingOf(context).top;

    return ColoredBox(
      color: AppColors.paper,
      child: ListView(
        padding: EdgeInsets.fromLTRB(24, top + 20, 24, 32),
        children: [
          const Text(
            '成篇，助你从声音到成文。',
            style: TextStyle(
              fontFamily: AppTheme.wenKai,
              fontSize: 22,
              height: 1.45,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 24),
          QuietButton(
            label: '开始录音',
            accent: true,
            expanded: true,
            leading: const LineIcon(LineIconKind.mic, size: 18, color: AppColors.cinnabar),
            onTap: () => startNewRecording(ref, context),
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              const Expanded(
                child: Text('未完成与最近文稿', style: TextStyle(fontSize: 13, color: AppColors.inkMuted)),
              ),
              TextAction('查看全部', onTap: () => ref.read(shellTabProvider.notifier).set(1)),
            ],
          ),
          const SizedBox(height: 4),
          const Hairline(),
          if (recent.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Text(
                '还没有文稿。想写的话，可以先说一段。',
                style: TextStyle(fontFamily: AppTheme.wenKai, fontSize: 16, height: 1.6, color: AppColors.ink),
              ),
            )
          else
            ..._rows(ref, recent),
          const SizedBox(height: 8),
          const Hairline(),
          const SizedBox(height: 18),
          const Text('今日字数', style: TextStyle(fontSize: 13, color: AppColors.inkMuted)),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${formatCount(todayWords)} 字',
                style: const TextStyle(
                  fontFamily: AppTheme.wenKai,
                  fontSize: 32,
                  height: 1.1,
                  color: AppColors.ink,
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  yesterdayWords == 0 && todayWords == 0
                      ? '今天还没动笔'
                      : (delta >= 0 ? '较昨日 +${formatCount(delta)} 字' : '较昨日 ${formatCount(delta)} 字'),
                  style: const TextStyle(fontSize: 13, color: AppColors.inkMuted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Hairline(),
          _ActionRow(
            icon: LineIconKind.import,
            title: '导入音频',
            subtitle: '支持 mp3、m4a、wav',
            onTap: () => importAudioAndOpen(ref, context),
          ),
          const Hairline(),
          _ActionRow(
            icon: LineIconKind.plus,
            title: '新建空白文稿',
            subtitle: '从空白开始写作',
            onTap: () => createBlankAndOpen(ref),
          ),
        ],
      ),
    );
  }

  List<Widget> _rows(WidgetRef ref, List<Draft> list) {
    final out = <Widget>[];
    for (var i = 0; i < list.length; i++) {
      if (i > 0) out.add(const Hairline());
      out.add(DraftRow(draft: list[i], onTap: () => openDraft(ref, list[i].id)));
    }
    return out;
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final LineIconKind icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      overlayColor: WidgetStateProperty.all(AppColors.ink.withValues(alpha: 0.04)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.hairline),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: LineIcon(icon, size: 18, color: AppColors.ink, stroke: 1.3),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 15, height: 1.3, color: AppColors.ink)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: const TextStyle(fontSize: 12, height: 1.3, color: AppColors.inkMuted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
