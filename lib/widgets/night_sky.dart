import 'package:flutter/material.dart';
import '../models/history_entry.dart';
import '../services/sky_logic.dart';
import '../theme/app_theme.dart';

/// Profile's night sky (DESIGN.md 14): "Lamps lit" as a big number, then a
/// window onto the sky with one star per session: completed = a bright star
/// with a soft glow, ended early = a small dim star. Brightness AND size
/// differ, so the two are not told apart by colour alone. Drawn once (no
/// animation); the screen reader hears the same numbers as a sentence.
class NightSky extends StatelessWidget {
  final List<HistoryEntry> history;
  const NightSky(this.history, {super.key});

  @override
  Widget build(BuildContext context) {
    final lit = lampsLit(history);
    final early = history.length - lit;
    final muted = mutedOf(context);
    return Semantics(
      label:
          '$lit lamp${lit == 1 ? '' : 's'} lit'
          '${early > 0 ? ', $early ended early' : ''}. '
          'One star per session.',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$lit',
                  style: AppText.title.copyWith(fontWeight: FontWeight.w300),
                ),
                TextSpan(
                  text: ' lamp${lit == 1 ? '' : 's'} lit',
                  style: AppText.body.copyWith(color: muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AspectRatio(
            aspectRatio: 16 / 10,
            child: RepaintBoundary(
              child: CustomPaint(painter: NightSkyPainter(skyStars(history))),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            history.isEmpty
                ? 'Your first session will be your first star.'
                : 'One star per session. Bright: finished. Small: ended '
                      'early. Twin: neither of you left the app.',
            style: AppText.caption.copyWith(color: muted),
          ),
        ],
      ),
    );
  }
}

class NightSkyPainter extends CustomPainter {
  final List<SkyStar> stars;
  const NightSkyPainter(this.stars);

  @override
  void paint(Canvas canvas, Size size) {
    final glass = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(20),
    );
    canvas.drawRRect(glass, Paint()..color = AppColors.night);
    canvas.save();
    canvas.clipRRect(glass);
    for (final s in stars) {
      final c = Offset(s.x * size.width, s.y * size.height);
      if (s.twin) {
        // Twin star: two close stars and a thread of light between them.
        final a = c + const Offset(-5, 1), b = c + const Offset(5, -1);
        canvas.drawLine(
            a,
            b,
            Paint()
              ..color = AppColors.lamp.withValues(alpha: 0.5)
              ..strokeWidth = 1);
        canvas.drawCircle(a, 2.2, Paint()..color = AppColors.star);
        canvas.drawCircle(b, 2.2, Paint()..color = AppColors.seaglass);
      } else if (s.lit) {
        canvas.drawCircle(
          c,
          7,
          Paint()
            ..shader = RadialGradient(
              colors: [
                AppColors.lamp.withValues(alpha: 0.35),
                AppColors.lamp.withValues(alpha: 0),
              ],
            ).createShader(Rect.fromCircle(center: c, radius: 7)),
        );
        canvas.drawCircle(c, 2.2, Paint()..color = AppColors.star);
      } else {
        canvas.drawCircle(
          c,
          1.2,
          Paint()..color = AppColors.mutedOnDark.withValues(alpha: 0.6),
        );
      }
    }
    canvas.restore();
    canvas.drawRRect(
      glass,
      Paint()
        ..color = AppColors.mutedOnDark.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(NightSkyPainter old) => old.stars != stars;
}
