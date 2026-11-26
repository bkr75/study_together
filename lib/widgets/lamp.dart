import 'dart:math';
import 'package:flutter/material.dart';
import '../services/glow_logic.dart';
import '../services/motion_settings.dart';
import '../theme/app_theme.dart';
import 'ui.dart';

// The "Two Lamps" (DESIGN.md 1 and 7). Everything is drawn with paths and
// gradients: no image assets, no animation package.

/// Owns the ONE breathing AnimationController (10 s loop) that all lamps on
/// a screen share, and hands it to [builder]. The controller stops (glow is
/// drawn static) when the app goes to the background, when the phone's
/// "remove animations" setting is on, or when "Reduce motion" is on.
class Breathing extends StatefulWidget {
  final Widget Function(BuildContext context, Animation<double> breath) builder;
  const Breathing({super.key, required this.builder});

  @override
  State<Breathing> createState() => _BreathingState();
}

class _BreathingState extends State<Breathing>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 10),
  );
  bool _foreground = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    reduceMotion.addListener(_sync);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync(); // also runs when MediaQuery (disableAnimations) changes
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Paused, hidden or inactive: no frames are spent on a glow nobody sees.
    _foreground = state == AppLifecycleState.resumed;
    _sync();
  }

  void _sync() {
    if (!mounted) return;
    if (_foreground && animationsOn(context)) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
      _controller.value = 0; // sin(0) = 0: the glow sits at its middle size
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    reduceMotion.removeListener(_sync);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _controller);
}

/// Lamp colour: mine is amber, my partner's is seaglass; a break mixes in
/// the cool grey so it reads "dimmer and cooler", not a different person.
Color lampColor({required bool isMine, required GlowTint tint}) {
  final base = isMine ? AppColors.lamp : AppColors.seaglass;
  return tint == GlowTint.cool
      ? Color.lerp(base, AppColors.mutedOnDark, 0.5)!
      : base;
}

/// One desk lamp with its glow, plus its label (nickname or "You").
/// [state] is the status from the database ("studying", "break", "ended");
/// anything else (null, "off") draws the lamp unlit.
class LampWidget extends StatelessWidget {
  final String? state;
  final bool isMine;
  final String label;
  final String? intentLabel; // filled in when intents are built
  final Animation<double>? breath; // null = static glow
  final double size;
  final bool twoLineLabel; // keep room for 2 label lines (side-by-side lamps)
  const LampWidget({
    super.key,
    required this.state,
    required this.isMine,
    required this.label,
    this.intentLabel,
    this.breath,
    this.size = 96,
    this.twoLineLabel = false,
  });

  String get _spoken {
    final who = isMine ? 'Your lamp' : "$label's lamp";
    final how = switch (state) {
      'studying' => 'studying',
      'break' => 'on a break',
      _ => 'out',
    };
    return '$who, $how';
  }

  @override
  Widget build(BuildContext context) {
    final spec = glowFor(state);
    final color = lampColor(isMine: isMine, tint: spec.tint);
    return Semantics(
      label: _spoken,
      excludeSemantics: true, // one clear sentence instead of three fragments
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RepaintBoundary(
            // Level changes (lighting up, dimming, going out) fade over
            // 600 ms; "Reduce motion" makes them instant.
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: spec.level),
              duration: animationsOn(context)
                  ? const Duration(milliseconds: 600)
                  : Duration.zero,
              curve: Curves.easeOut,
              builder: (context, level, _) => CustomPaint(
                size: Size(size, size * 1.15),
                painter: LampPainter(
                  level: level,
                  color: color,
                  calm: spec.tint == GlowTint.cool,
                  breath: breath,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Stack(alignment: Alignment.topCenter, children: [
            // Invisible two-line text: reserves the height of the longest
            // label, so "You" and "Anonymous student" end at the same y.
            if (twoLineLabel)
              const Opacity(
                  opacity: 0, child: Text('.\n.', style: AppText.label)),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppText.label,
            ),
          ]),
          if (intentLabel != null)
            Text(
              intentLabel!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption.copyWith(color: mutedOf(context)),
            ),
        ],
      ),
    );
  }
}

/// One side of the session table: a lamp with its status chip under it.
/// "You" and the partner both use it, so the two sides have the same width
/// and their chips line up.
class LampSide extends StatelessWidget {
  final LampWidget lamp;
  final String? chipState; // "studying" / "break" / "ended"; null = no chip
  const LampSide({super.key, required this.lamp, required this.chipState});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 104,
        child: Column(children: [
          lamp,
          const SizedBox(height: 6),
          FittedBox(fit: BoxFit.scaleDown, child: statusChipFor(chipState)),
        ]),
      );
}

/// Paints the lamp on a 100 x 115 grid, scaled to the widget size.
/// [breath] is passed as `repaint`, so breathing only repaints this canvas;
/// no widget is rebuilt per frame.
class LampPainter extends CustomPainter {
  final double level; // 0 = out, 1 = full glow
  final Color color;
  final bool calm; // break: smaller breathing amplitude
  final Animation<double>? breath;
  LampPainter({
    required this.level,
    required this.color,
    this.calm = false,
    this.breath,
  }) : super(repaint: breath);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100);
    final wave = breath == null ? 0.0 : sin(2 * pi * breath!.value);
    final pulse = 1 + (calm ? 0.04 : 0.10) * wave;

    if (level > 0) {
      // Soft round glow around the bulb.
      const center = Offset(50, 58);
      final r = 44 * pulse;
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              color.withValues(alpha: (0.55 * level * pulse).clamp(0.0, 1.0)),
              color.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: center, radius: r)),
      );
      // Cone of light falling on the table.
      final cone = Path()
        ..moveTo(30, 52)
        ..lineTo(70, 52)
        ..lineTo(92, 112)
        ..lineTo(8, 112)
        ..close();
      canvas.drawPath(
        cone,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color.withValues(alpha: 0.35 * level),
              color.withValues(alpha: 0),
            ],
          ).createShader(const Rect.fromLTRB(8, 52, 92, 112)),
      );
    }

    // Stem and base (always visible, 5.7:1 on ink, so an unlit lamp is
    // still recognisable).
    final metal = Paint()
      ..color = AppColors.mutedOnDark
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(50, 52), const Offset(50, 108), metal);
    canvas.drawRRect(
      RRect.fromLTRBR(32, 106, 68, 112, const Radius.circular(3)),
      metal,
    );

    // Shade: dark when out, takes the lamp colour as it lights up.
    final shade = Path()
      ..moveTo(40, 30)
      ..lineTo(60, 30)
      ..lineTo(72, 52)
      ..lineTo(28, 52)
      ..close();
    canvas.drawPath(
      shade,
      Paint()..color = Color.lerp(AppColors.inkRaised, color, 0.9 * level)!,
    );
    canvas.drawPath(
      shade,
      Paint()
        ..color = AppColors.mutedOnDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeJoin = StrokeJoin.round,
    );
    if (level > 0) {
      canvas.drawCircle(
        const Offset(50, 55),
        4,
        Paint()..color = AppColors.star.withValues(alpha: level),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(LampPainter old) =>
      old.level != level ||
      old.color != color ||
      old.calm != calm ||
      old.breath != breath;
}

/// The "pool of light" on the table between the lamps. Its width is the part
/// of the current phase still left (1.0 = phase just started), so it shrinks
/// as time passes. Decorative: the progress line carries the screen-reader text.
class PoolOfLight extends StatelessWidget {
  final double fraction; // remainingInPhase / phase length
  final double level; // same glow level as my lamp
  final Color color;
  final Animation<double>? breath;
  final double height;
  const PoolOfLight({
    super.key,
    required this.fraction,
    required this.level,
    required this.color,
    this.breath,
    this.height = 110,
  });

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      // fraction changes once a second; glide over that second (or jump
      // when motion is reduced), like the progress line.
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: fraction.clamp(0.0, 1.0)),
        duration: animationsOn(context)
            ? const Duration(seconds: 1)
            : Duration.zero,
        builder: (context, f, _) => CustomPaint(
          size: Size(double.infinity, height),
          painter: PoolPainter(
            fraction: f,
            level: level,
            color: color,
            breath: breath,
          ),
        ),
      ),
    ),
  );
}

class PoolPainter extends CustomPainter {
  final double fraction;
  final double level;
  final Color color;
  final Animation<double>? breath;
  PoolPainter({
    required this.fraction,
    required this.level,
    required this.color,
    this.breath,
  }) : super(repaint: breath);

  @override
  void paint(Canvas canvas, Size size) {
    if (level <= 0 || fraction <= 0) return;
    final wave = breath == null ? 0.0 : sin(2 * pi * breath!.value);
    final rx = size.width / 2 * fraction * (1 + 0.03 * wave);
    final ry = 6 + 10 * fraction;
    // An ellipse with a radial gradient: draw a unit circle in a canvas that
    // is stretched to the ellipse, so the gradient is stretched too.
    canvas.save();
    canvas.translate(size.width / 2, size.height - 14);
    canvas.scale(rx, ry);
    canvas.drawCircle(
      Offset.zero,
      1,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: 0.6 * level),
            color.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: 1)),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(PoolPainter old) =>
      old.fraction != fraction ||
      old.level != level ||
      old.color != color ||
      old.breath != breath;
}

/// One small dot per cycle under the timer (DESIGN.md 11.3): done = filled
/// star, current = lamp amber gently pulsing with [breath], upcoming = faint.
class CycleDots extends StatelessWidget {
  final List<DotState> dots;
  final Animation<double>? breath;
  const CycleDots(this.dots, {super.key, this.breath});

  Widget _dot(Color color) => Container(
    width: 8,
    height: 8,
    margin: const EdgeInsets.symmetric(horizontal: 4),
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );

  @override
  Widget build(BuildContext context) {
    final current = dots.indexOf(DotState.current);
    final done = dots.where((d) => d == DotState.done).length;
    return Semantics(
      label: current >= 0
          ? 'Cycle ${current + 1} of ${dots.length}'
          : '$done of ${dots.length} cycles done',
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final d in dots)
            switch (d) {
              DotState.done => _dot(AppColors.star),
              DotState.upcoming => _dot(AppColors.lineOnDark),
              DotState.current => breath == null
                  ? _dot(AppColors.lamp)
                  : RepaintBoundary(
                      child: AnimatedBuilder(
                        animation: breath!,
                        builder: (_, _) => Opacity(
                          // 0.55..1.0, same 10 s wave as the lamps
                          opacity: 0.775 + 0.225 * sin(2 * pi * breath!.value),
                          child: _dot(AppColors.lamp),
                        ),
                      ),
                    ),
            },
        ],
      ),
    );
  }
}
