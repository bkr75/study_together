import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'lamp.dart';

/// Size (dp) of the lamp pair on the launch screen and in the intro, so the
/// system's launch image and the first Flutter frame line up. It fits inside
/// Android 12's launch-icon circle (192 dp).
const launchLampsSize = 178.0;

/// The app's mark (DESIGN.md 22): two desk lamps side by side, mine (lamp
/// colour) on the left and the partner's (seaglass) on the right, their
/// pools of light meeting on a shared desk. The same drawing makes the app
/// icon, the launch screen and the opening animation, so they match exactly
/// (tool/render_brand_test.dart renders the images from this class).
class LampPairPainter extends CustomPainter {
  final double mine; // my lamp: 0 = out, 1 = lit
  final double pull; // my chain: 0 = at rest, 1 = pulled
  const LampPairPainter({this.mine = 1, this.pull = 0});

  /// Each lamp's drawing width as a share of the square canvas.
  static const lampWidth = 0.5;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final w = s * lampWidth;
    // Desk a little below the middle; the lamps overlap slightly in the
    // middle so their light meets ("together").
    final top = s * 0.5 - 70 * (w / 100);
    void lamp(double left, Color color, double level, double pull) {
      canvas.save();
      canvas.translate(left, top);
      LampPainter(
        level: level,
        color: color,
        pull: pull,
      ).paint(canvas, Size(w, w * 1.2));
      canvas.restore();
    }

    lamp(s * 0.5 - w + s * 0.06, AppColors.lamp, mine, pull);
    lamp(s * 0.5 - s * 0.06, AppColors.seaglass, 1, 0);
  }

  @override
  bool shouldRepaint(LampPairPainter old) =>
      old.mine != mine || old.pull != pull;
}
