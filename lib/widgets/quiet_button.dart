import 'package:chengpian/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

class QuietButton extends StatelessWidget {
  const QuietButton({
    super.key,
    required this.label,
    required this.onTap,
    this.filled = false,
    this.accent = false,
    this.expanded = false,
    this.enabled = true,
    this.leading,
  });

  final String label;
  final VoidCallback? onTap;
  final bool filled;
  final bool accent;
  final bool expanded;
  final bool enabled;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final Color fg;
    final Color bg;
    final Color border;
    if (!enabled) {
      fg = AppColors.inkFaint;
      bg = AppColors.paperSunken;
      border = AppColors.hairline;
    } else if (accent) {
      fg = AppColors.cinnabar;
      bg = AppColors.paper;
      border = AppColors.cinnabar;
    } else if (filled) {
      fg = AppColors.paper;
      bg = AppColors.ink;
      border = AppColors.ink;
    } else {
      fg = AppColors.ink;
      bg = Colors.transparent;
      border = AppColors.ink;
    }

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
            color: fg,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(10),
        overlayColor: WidgetStateProperty.all(AppColors.ink.withValues(alpha: 0.06)),
        child: Ink(
          decoration: BoxDecoration(
            color: bg,
            border: Border.all(color: border, width: 1),
            borderRadius: BorderRadius.circular(10),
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

class InkChoice extends StatelessWidget {
  const InkChoice(this.label, this.selected, this.onTap, {super.key});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.ink : Colors.transparent,
          border: Border.all(color: selected ? AppColors.ink : AppColors.hairline),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            height: 1.2,
            color: selected ? AppColors.paper : AppColors.ink,
          ),
        ),
      ),
    );
  }
}
