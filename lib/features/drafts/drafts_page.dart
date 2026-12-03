import 'package:chengpian/app/actions.dart';
import 'package:chengpian/app/providers.dart';
import 'package:chengpian/core/theme/app_colors.dart';
import 'package:chengpian/models/draft.dart';
import 'package:chengpian/widgets/draft_row.dart';
import 'package:chengpian/widgets/empty_hint.dart';
import 'package:chengpian/widgets/hairline.dart';
import 'package:chengpian/widgets/quiet_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class DraftsPage extends ConsumerStatefulWidget {
  const DraftsPage({super.key});

  @override
  ConsumerState<DraftsPage> createState() => _DraftsPageState();
}

class _DraftsPageState extends ConsumerState<DraftsPage> {
  DraftFilter _filter = DraftFilter.all;

  static const _filters = [
    DraftFilter.all,
    DraftFilter.recording,
    DraftFilter.transcribed,
    DraftFilter.pending,
    DraftFilter.completed,
    DraftFilter.published,
  ];

  @override
  Widget build(BuildContext context) {
    final drafts = ref.watch(draftListProvider).value ?? const <Draft>[];
    final visible = drafts.where(_filter.matches).toList();
    final top = MediaQuery.paddingOf(context).top;

    return ColoredBox(
      color: AppColors.paper,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: top + 12),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                for (final f in _filters)
                  Padding(
                    padding: const EdgeInsets.only(right: 8, top: 4, bottom: 4),
                    child: InkChoice(f.label, _filter == f, () => setState(() => _filter = f)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          const Hairline(),
          Expanded(
            child: visible.isEmpty
                ? ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    children: const [
                      EmptyHint(title: '这里还是空的', detail: '可以从开始录音入手，或先新建一篇空白文稿。'),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(24, 4, 24, 32),
                    itemCount: visible.length,
                    separatorBuilder: (_, _) => const Hairline(),
                    itemBuilder: (context, i) {
                      final draft = visible[i];
                      return DraftRow(
                        draft: draft,
                        onTap: () => openDraft(ref, draft.id),
                        onLongPress: () => _confirmDelete(draft),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(Draft draft) async {
    final ok = await showQuietConfirm(
      context,
      title: '删除这篇文稿？',
      body: '「${draft.displayTitle}」会被从稿库里拿掉，录音文件如果还在本地，也不会再从这里打开。',
      confirm: '删除',
    );
    if (!ok) return;
    await ref.read(draftListProvider.notifier).delete(draft.id);
    if (mounted) showQuietSnack(context, '已删除。');
  }
}
