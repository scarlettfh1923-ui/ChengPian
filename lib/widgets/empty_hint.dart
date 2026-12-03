import 'package:chengpian/core/theme/app_colors.dart';
import 'package:chengpian/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

class EmptyHint extends StatelessWidget {
  const EmptyHint({super.key, required this.title, this.detail});

  final String title;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: AppTheme.wenKai,
              fontSize: 18,
              height: 1.5,
              color: AppColors.ink,
            ),
          ),
          if (detail != null) ...[
            const SizedBox(height: 8),
            Text(
              detail!,
              style: const TextStyle(fontSize: 14, height: 1.6, color: AppColors.inkMuted),
            ),
          ],
        ],
      ),
    );
  }
}
