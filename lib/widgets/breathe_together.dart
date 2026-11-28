import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show Ticker;
import '../services/breath_logic.dart';
import '../services/motion_settings.dart';
import '../theme/app_theme.dart';

/// "Breathe together" (DESIGN.md 23), shown during a break. Two soft lights,
/// my lamp's colour and my partner's seaglass, swell as we breathe in and
/// drift towards each other until they overlap with full lungs; they part
/// again as we breathe out. Both phones compute the same breath from
/// [breakStart], so partners breathe in step without anything being sent.
class BreatheTogether extends StatefulWidget {
  /// When the break started, on this phone's clock (derived from the shared
  /// server time by the session screen).
  final DateTime breakStart;
  const BreatheTogether({super.key, required this.breakStart});

  @override
  State<BreatheTogether> createState() => _BreatheTogetherState();
}

class _BreatheTogetherState extends State<BreatheTogether>
    with SingleTickerProviderStateMixin {
  Ticker? _ticker;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Smooth, every frame, only when motion is allowed. Otherwise the
    // session screen's 1 s rebuild moves it on in steps.
    final animate = animationsOn(context);
    if (animate && _ticker == null) {
      _ticker = createTicker((_) => setState(() {}))..start();
    } else if (!animate && _ticker != null) {
      _ticker!.dispose();
      _ticker = null;
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final b = breathAt(DateTime.now().difference(widget.breakStart));
    final muted = mutedOf(context);
    return Semantics(
      // One calm description instead of a cue every few seconds.
      label:
          'Breathe together with your partner: '
          'in for 4 seconds, hold for 4, out for 6.',
      excludeSemantics: true,
      child: Column(
        children: [
          SizedBox(
            height: 120,
            width: double.infinity,
            child: CustomPaint(painter: _TwoLights(b.fullness)),
          ),
          const SizedBox(height: 4),
          Text(
            '${breathCue[b.step]}  ${b.secondsLeft}',
            style: AppText.bodyLarge.copyWith(color: AppColors.star),
          ),
          const SizedBox(height: 2),
          Text(
            'Breathe together · in step with your partner',
            textAlign: TextAlign.center,
            style: AppText.caption.copyWith(color: muted),
          ),
        ],
      ),
    );
  }
}

/// Two radial glows that grow with [fullness] (0..1) and move together.
class _TwoLights extends CustomPainter {
  final double fullness;
  const _TwoLights(this.fullness);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final maxR = size.height / 2;
    final r = maxR * (0.45 + 0.55 * fullness);
    // Apart when empty, overlapping when full.
    final apart = maxR * (0.9 - 0.75 * fullness);
    // A faint ring shows how big a full breath is.
    canvas.drawCircle(
      c,
      maxR - 1,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = AppColors.lineOnDark,
    );
    void glow(Offset at, Color color) => canvas.drawCircle(
      at,
      r,
      Paint()
        ..blendMode = BlendMode
            .plus // where they overlap, light adds up
        ..shader = RadialGradient(
          colors: [color.withValues(alpha: 0.55), color.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: at, radius: r)),
    );
    glow(c - Offset(apart, 0), AppColors.lamp);
    glow(c + Offset(apart, 0), AppColors.seaglass);
  }

  @override
  bool shouldRepaint(_TwoLights old) => old.fullness != fullness;
}
