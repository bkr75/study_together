import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// App logo: two overlapping lamp glows on an ink tile (DESIGN.md idea),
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
        Paint()..color = AppColors.ink);
    // Two overlapping lamp glows on the night table: yours and your partner's.
    canvas.drawCircle(const Offset(28.5, 36), 15.75,
        Paint()..color = AppColors.lamp.withValues(alpha: 0.92));
    canvas.drawCircle(const Offset(43.5, 36), 15.75,
        Paint()..color = AppColors.seaglass.withValues(alpha: 0.85));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
