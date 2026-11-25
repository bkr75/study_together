import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// The Figma logo, painted from the same geometry as its SVG (72 x 72 grid),
/// so it stays sharp at any size without an SVG package.
class AppLogo extends StatelessWidget {
  final double size;
  const AppLogo({super.key, this.size = 72});

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _LogoPainter());
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 72);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(0, 0, 72, 72), const Radius.circular(22.5)),
        Paint()..color = AppColors.primary);
    canvas.drawCircle(
        const Offset(28.5, 36), 15.75, Paint()..color = AppColors.cream);
    canvas.drawCircle(const Offset(43.5, 36), 15.75,
        Paint()..color = AppColors.honey.withValues(alpha: 0.92));
    canvas.drawPath(
        Path()
          ..moveTo(36, 24.75)
          ..lineTo(36, 36)
          ..lineTo(42.75, 39.75),
        Paint()
          ..color = AppColors.text
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
