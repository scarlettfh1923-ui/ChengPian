import 'package:chengpian/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

class QuietButton extends StatelessWidget {
  const QuietButton({
    super.key,
    required this.label,
    required this.onTap,
    this.filled = false,
    this.expanded = false,
    this.enabled = true,
    this.leading,
  });

  final String label;
  final VoidCallback? onTap;
  final bool filled;
  final bool expanded;
  final bool enabled;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final child = Row(
      mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: 8)],
        Text(
          label,
          style: TextStyle(
            fontSize: 15,
            height: 1.2,
            color: !enabled
                ? AppColors.inkFaint
                : filled
                    ? AppColors.paper
                    : AppColors.ink,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        overlayColor: WidgetStateProperty.all(AppColors.ink.withValues(alpha: 0.06)),
        child: Ink(
          decoration: BoxDecoration(
            color: !enabled
                ? AppColors.paperSunken
                : filled
                    ? AppColors.ink
                    : Colors.transparent,
            border: filled
                ? null
                : const Border.fromBorderSide(BorderSide(color: AppColors.ink, width: 1)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
            child: child,
          ),
        ),
      ),
    );
  }
}

class TextAction extends StatelessWidget {
  const TextAction(this.label, {super.key, required this.onTap, this.color});

  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            height: 1.3,
            color: color ?? AppColors.ink,
            decoration: TextDecoration.underline,
            decorationColor: (color ?? AppColors.ink).withValues(alpha: 0.35),
            decorationThickness: 1,
          ),
        ),
      ),
    );
  }
}
