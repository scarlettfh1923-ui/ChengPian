import 'package:chengpian/core/theme/app_colors.dart';
import 'package:chengpian/core/theme/app_theme.dart';
import 'package:chengpian/core/utils/time_label.dart';
import 'package:chengpian/models/draft.dart';
import 'package:material_ui/material_ui.dart';

class DraftRow extends StatelessWidget {
  const DraftRow({super.key, required this.draft, required this.onTap, this.onLongPress});

  final Draft draft;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final meta = StringBuffer(draft.status.label);
    if (draft.wordCount > 0) {
      meta.write('  ·  ${formatCount(draft.wordCount)} 字');
    }
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      overlayColor: WidgetStateProperty.all(AppColors.ink.withValues(alpha: 0.04)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    draft.displayTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: AppTheme.wenKai,
                      fontSize: 17,
                      height: 1.35,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    meta.toString(),
                    style: const TextStyle(
                      fontSize: 12.5,
                      height: 1.3,
                      color: AppColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                formatMonthDayTime(draft.updatedAt),
                style: const TextStyle(fontSize: 12, height: 1.3, color: AppColors.inkFaint),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
