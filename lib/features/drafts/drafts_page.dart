import 'package:chengpian/app/actions.dart';
import 'package:chengpian/app/providers.dart';
import 'package:chengpian/core/theme/app_colors.dart';
import 'package:chengpian/models/draft.dart';
import 'package:chengpian/widgets/draft_row.dart';
import 'package:chengpian/widgets/empty_hint.dart';
import 'package:chengpian/widgets/hairline.dart';
import 'package:chengpian/widgets/page_header.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class DraftsPage extends ConsumerStatefulWidget {
  const DraftsPage({super.key});

  @override
  ConsumerState<DraftsPage> createState() => _DraftsPageState();
}

class _DraftsPageState extends ConsumerState<DraftsPage> {
  DraftFilter _filter = DraftFilter.all;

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
          SizedBox(height: top),
          const PageHeader(title: '稿库', subtitle: '按状态看看所有文稿'),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                for (final f in DraftFilter.values)
                  _FilterChip(
                    label: f.label,
                    selected: _filter == f,
                    onTap: () => setState(() => _filter = f),
                  ),
              ],
            ),
          ),
          const Hairline(),
          Expanded(
            child: visible.isEmpty
                ? ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    children: const [
                      EmptyHint(title: '这里还是空的', detail: '可以从首页开始录音，或先新建一篇空白文稿。'),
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

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            height: 1.2,
            color: selected ? AppColors.ink : AppColors.inkFaint,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            decoration: selected ? TextDecoration.underline : TextDecoration.none,
            decorationColor: AppColors.ink,
            decorationThickness: 1,
          ),
        ),
      ),
    );
  }
}
