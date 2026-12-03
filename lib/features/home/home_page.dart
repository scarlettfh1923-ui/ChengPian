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
    final asyncDrafts = ref.watch(draftListProvider);
    final drafts = asyncDrafts.value ?? const <Draft>[];
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final todayDrafts = drafts.where((d) => d.updatedAt.isAfter(todayStart)).toList();
    final todayWords = todayDrafts.fold<int>(0, (sum, d) => sum + countWords(d.body.isNotEmpty ? d.body : ''));
    final unfinished = drafts.where((d) => d.isUnfinished).take(5).toList();
    final completed = drafts.where((d) => d.status == DraftStatus.completed).take(5).toList();
    final top = MediaQuery.paddingOf(context).top;

    return ColoredBox(
      color: AppColors.paper,
      child: ListView(
        padding: EdgeInsets.fromLTRB(24, top + 20, 24, 32),
        children: [
          const Text(
            '成篇',
            style: TextStyle(
              fontFamily: AppTheme.wenKai,
              fontSize: 14,
              height: 1.3,
              color: AppColors.inkMuted,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            greetingFor(now),
            style: const TextStyle(
              fontFamily: AppTheme.wenKai,
              fontSize: 26,
              height: 1.4,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 28),
          QuietButton(
            label: '开始录音',
            filled: true,
            expanded: true,
            leading: const LineIcon(LineIconKind.mic, size: 18, color: AppColors.paper),
            onTap: () => startNewRecording(ref, context),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              TextAction('导入音频', onTap: () => importAudioAndOpen(ref, context)),
              const SizedBox(width: 20),
              TextAction('新建空白文稿', onTap: () => createBlankAndOpen(ref)),
            ],
          ),
          const SizedBox(height: 32),
          Text(
            '今日已写 $todayWords 字，动过 ${todayDrafts.length} 篇',
            style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.inkMuted),
          ),
          const SizedBox(height: 28),
          const Text('未完成', style: TextStyle(fontSize: 13, color: AppColors.inkMuted)),
          const SizedBox(height: 4),
          if (unfinished.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text(
                '还没有未完成的文稿。想写的话，可以先说一段。',
                style: TextStyle(fontFamily: AppTheme.wenKai, fontSize: 16, height: 1.6, color: AppColors.ink),
              ),
            )
          else
            ..._rows(ref, unfinished),
          const SizedBox(height: 24),
          const Text('最近成篇', style: TextStyle(fontSize: 13, color: AppColors.inkMuted)),
          const SizedBox(height: 4),
          if (completed.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text(
                '写成的文章会列在这里。',
                style: TextStyle(fontFamily: AppTheme.wenKai, fontSize: 16, height: 1.6, color: AppColors.ink),
              ),
            )
          else
            ..._rows(ref, completed),
        ],
      ),
    );
  }

  List<Widget> _rows(WidgetRef ref, List<Draft> list) {
    final out = <Widget>[];
    for (var i = 0; i < list.length; i++) {
      if (i > 0) out.add(const Hairline());
      out.add(
        DraftRow(
          draft: list[i],
          onTap: () => openDraft(ref, list[i].id),
        ),
      );
    }
    return out;
  }
}
