import 'package:chengpian/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// 克制的线框图标，避免机器人或花哨象形。
class LineIcon extends StatelessWidget {
  const LineIcon(this.kind, {super.key, this.size = 22, this.color, this.stroke = 1.4});

  final LineIconKind kind;
  final double size;
  final Color? color;
  final double stroke;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _LineIconPainter(kind, color ?? AppColors.ink, stroke),
    );
  }
}

enum LineIconKind { home, library, compose, settings, mic, import, plus, chevron, copy, share, close }

class _LineIconPainter extends CustomPainter {
  _LineIconPainter(this.kind, this.color, this.stroke);

  final LineIconKind kind;
  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final s = size.shortestSide;
    final inset = s * 0.16;
    final r = Rect.fromLTWH(inset, inset, s - inset * 2, s - inset * 2);

    switch (kind) {
      case LineIconKind.home:
        final path = Path()
          ..moveTo(r.left, r.center.dy + r.height * 0.08)
          ..lineTo(r.center.dx, r.top)
          ..lineTo(r.right, r.center.dy + r.height * 0.08)
          ..lineTo(r.right, r.bottom)
          ..lineTo(r.left, r.bottom)
          ..close();
        canvas.drawPath(path, paint);
        // a small door gap, very quiet
        canvas.drawLine(
          Offset(r.center.dx, r.bottom - r.height * 0.08),
          Offset(r.center.dx, r.center.dy + r.height * 0.12),
          paint,
        );
      case LineIconKind.library:
        canvas.drawRect(Rect.fromLTWH(r.left, r.top + 2, r.width * 0.28, r.height - 2), paint);
        canvas.drawRect(
          Rect.fromLTWH(r.left + r.width * 0.36, r.top, r.width * 0.28, r.height),
          paint,
        );
        canvas.drawRect(
          Rect.fromLTWH(r.left + r.width * 0.72, r.top + 4, r.width * 0.28, r.height - 4),
          paint,
        );
      case LineIconKind.compose:
        // a page with a short nib stroke
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(r.left, r.top, r.width * 0.72, r.height),
            const Radius.circular(1.5),
          ),
          paint,
        );
        final y1 = r.top + r.height * 0.28;
        final y2 = r.top + r.height * 0.48;
        canvas.drawLine(Offset(r.left + 4, y1), Offset(r.left + r.width * 0.52, y1), paint);
        canvas.drawLine(Offset(r.left + 4, y2), Offset(r.left + r.width * 0.42, y2), paint);
        final nib = Path()
          ..moveTo(r.right - 2, r.bottom - 2)
          ..lineTo(r.right - r.width * 0.22, r.bottom - 2)
          ..lineTo(r.right - 2, r.bottom - r.height * 0.28)
          ..close();
        canvas.drawPath(nib, paint);
      case LineIconKind.settings:
        // three horizontal sliders, different thumb positions
        void slider(double y, double thumbX) {
          canvas.drawLine(Offset(r.left, y), Offset(r.right, y), paint);
          canvas.drawCircle(Offset(thumbX, y), s * 0.07, paint);
        }
        slider(r.top + r.height * 0.2, r.left + r.width * 0.3);
        slider(r.center.dy, r.left + r.width * 0.65);
        slider(r.bottom - r.height * 0.2, r.left + r.width * 0.45);
      case LineIconKind.mic:
        final cap = Rect.fromCenter(
          center: Offset(r.center.dx, r.top + r.height * 0.34),
          width: r.width * 0.42,
          height: r.height * 0.55,
        );
        canvas.drawRRect(RRect.fromRectAndRadius(cap, const Radius.circular(8)), paint);
        final cup = Path()
          ..moveTo(r.left + 2, r.center.dy + 2)
          ..quadraticBezierTo(r.center.dx, r.bottom - 4, r.right - 2, r.center.dy + 2);
        canvas.drawPath(cup, paint);
        canvas.drawLine(
          Offset(r.center.dx, r.bottom - 6),
          Offset(r.center.dx, r.bottom),
          paint,
        );
      case LineIconKind.import:
        canvas.drawLine(Offset(r.center.dx, r.top), Offset(r.center.dx, r.bottom - 4), paint);
        canvas.drawLine(
          Offset(r.center.dx, r.bottom - 4),
          Offset(r.center.dx - 5, r.bottom - 10),
          paint,
        );
        canvas.drawLine(
          Offset(r.center.dx, r.bottom - 4),
          Offset(r.center.dx + 5, r.bottom - 10),
          paint,
        );
        canvas.drawLine(Offset(r.left, r.bottom), Offset(r.right, r.bottom), paint);
      case LineIconKind.plus:
        canvas.drawLine(Offset(r.center.dx, r.top), Offset(r.center.dx, r.bottom), paint);
        canvas.drawLine(Offset(r.left, r.center.dy), Offset(r.right, r.center.dy), paint);
      case LineIconKind.chevron:
        canvas.drawLine(
          Offset(r.right - 4, r.top + 2),
          Offset(r.left + 2, r.center.dy),
          paint,
        );
        canvas.drawLine(
          Offset(r.left + 2, r.center.dy),
          Offset(r.right - 4, r.bottom - 2),
          paint,
        );
      case LineIconKind.copy:
        canvas.drawRect(Rect.fromLTWH(r.left + 4, r.top, r.width - 4, r.height - 4), paint);
        canvas.drawRect(Rect.fromLTWH(r.left, r.top + 4, r.width - 4, r.height - 4), paint);
      case LineIconKind.share:
        canvas.drawLine(Offset(r.left, r.bottom), Offset(r.right, r.bottom), paint);
        canvas.drawLine(Offset(r.center.dx, r.top), Offset(r.center.dx, r.bottom - 2), paint);
        canvas.drawLine(Offset(r.center.dx, r.top), Offset(r.center.dx - 5, r.top + 7), paint);
        canvas.drawLine(Offset(r.center.dx, r.top), Offset(r.center.dx + 5, r.top + 7), paint);
      case LineIconKind.close:
        canvas.drawLine(Offset(r.left, r.top), Offset(r.right, r.bottom), paint);
        canvas.drawLine(Offset(r.right, r.top), Offset(r.left, r.bottom), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _LineIconPainter oldDelegate) {
    return oldDelegate.kind != kind || oldDelegate.color != color || oldDelegate.stroke != stroke;
  }
}
