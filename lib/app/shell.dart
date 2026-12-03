import 'package:chengpian/app/providers.dart';
import 'package:chengpian/core/theme/app_colors.dart';
import 'package:chengpian/features/compose/compose_page.dart';
import 'package:chengpian/features/drafts/drafts_page.dart';
import 'package:chengpian/features/home/home_page.dart';
import 'package:chengpian/features/settings/settings_page.dart';
import 'package:chengpian/widgets/app_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(shellTabProvider);
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: AppColors.paper,
      // 一级页只用底栏，不用 AppBar。
      body: Column(
        children: [
          Expanded(
            child: IndexedStack(
              index: index,
              children: const [
                HomePage(),
                DraftsPage(),
                ComposePage(),
                SettingsPage(),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1, color: AppColors.hairline),
          Padding(
            padding: EdgeInsets.only(bottom: bottom),
            child: SizedBox(
              height: 56,
              child: Row(
                children: [
                  _TabItem(
                    label: '首页',
                    kind: LineIconKind.home,
                    selected: index == 0,
                    onTap: () => ref.read(shellTabProvider.notifier).set(0),
                  ),
                  _TabItem(
                    label: '稿库',
                    kind: LineIconKind.library,
                    selected: index == 1,
                    onTap: () => ref.read(shellTabProvider.notifier).set(1),
                  ),
                  _TabItem(
                    label: '创作',
                    kind: LineIconKind.compose,
                    selected: index == 2,
                    onTap: () => ref.read(shellTabProvider.notifier).set(2),
                  ),
                  _TabItem(
                    label: '设置',
                    kind: LineIconKind.settings,
                    selected: index == 3,
                    onTap: () => ref.read(shellTabProvider.notifier).set(3),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.label,
    required this.kind,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final LineIconKind kind;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.ink : AppColors.inkFaint;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        overlayColor: WidgetStateProperty.all(AppColors.ink.withValues(alpha: 0.04)),
        child: Stack(
          children: [
            if (selected)
              Align(
                alignment: Alignment.topCenter,
                child: Container(
                  margin: const EdgeInsets.only(top: 0),
                  width: 22,
                  height: 2,
                  color: AppColors.cinnabar,
                ),
              ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                LineIcon(kind, size: 22, color: color, stroke: selected ? 1.6 : 1.3),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.2,
                    color: color,
                    fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
