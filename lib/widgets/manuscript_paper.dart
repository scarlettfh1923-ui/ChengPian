import 'package:chengpian/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// 正文背后极淡的横线与左边线，只用来分层，不糊住字。
class ManuscriptPaper extends StatelessWidget {
  const ManuscriptPaper({
    super.key,
    required this.child,
    this.lineHeight = 34.2,
    this.padLeft = 14,
  });

  final Widget child;
  final double lineHeight;
  final double padLeft;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ManuscriptPainter(lineHeight: lineHeight, padLeft: padLeft),
      child: child,
    );
  }
}

class _ManuscriptPainter extends CustomPainter {
  _ManuscriptPainter({required this.lineHeight, required this.padLeft});

  final double lineHeight;
  final double padLeft;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.grid
      ..strokeWidth = 1;
    var y = lineHeight;
    while (y < size.height) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      y += lineHeight;
    }
    if (padLeft > 0 && size.height > 0) {
      canvas.drawLine(Offset(padLeft, 0), Offset(padLeft, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ManuscriptPainter oldDelegate) {
    return oldDelegate.lineHeight != lineHeight || oldDelegate.padLeft != padLeft;
  }
}
