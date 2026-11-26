import 'dart:math';
import 'package:flutter/material.dart';
import '../services/glow_logic.dart';
import '../services/motion_settings.dart';
import '../theme/app_haptics.dart';
import '../theme/app_theme.dart';
import 'lamp.dart';

/// "Room light" (DESIGN.md 12): a night desk seen from the side. My lamp
/// stands in front, my partner's a little further back. When a lamp is lit,
/// its colour washes over the whole room and the stars outside fade, so the
/// light IS the interface: a lit room means someone is studying.
///
/// My lamp starts out; [DeskSceneState.switchOn] pulls its chain and lights
/// it (the moment of committing to study). Nothing here repeats on its own
/// except the partner's breathing glow, and only when [breath] is given.
class DeskScene extends StatefulWidget {
  final String? partnerState; // "studying"/"break"/"ended"; null = empty seat
  final bool partnerFaint; // Home: only a hint of a partner who may come
  final Animation<double>? breath; // null = static glow
  final Widget? caption; // small text at the top of the scene
  final double radius;
  const DeskScene({
    super.key,
    this.partnerState,
    this.partnerFaint = false,
    this.breath,
    this.caption,
    this.radius = 0,
  });

  @override
  State<DeskScene> createState() => DeskSceneState();
}

class DeskSceneState extends State<DeskScene>
    with SingleTickerProviderStateMixin {
  // One run: the chain is pulled down and springs back (first 30%), the
  // filament flickers once, then the lamp warms up to full.
  late final _switch = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  /// Pulls the chain and lights my lamp. Completes when the light is full;
  /// with motion off the lamp is simply on at once. Calling it again while
  /// it runs skips to the end (a tap never has to wait out the animation).
  Future<void> switchOn() async {
    if (_switch.isAnimating || _switch.value > 0) {
      _switch.value = 1;
      return;
    }
    AppHaptics.switchOn(); // one haptic, on the tap that commits
    if (!animationsOn(context)) {
      _switch.value = 1;
      return;
    }
    await _switch.forward().orCancel.catchError((_) {});
  }

  /// Lamp back off (e.g. after returning from the waiting screen).
  void reset() {
    if (mounted) _switch.value = 0;
  }

  @override
  void dispose() {
    _switch.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // A Stack whose only child is Positioned reports no intrinsic height, so
    // the scene can live inside FillScroll's IntrinsicHeight (see Home).
    return Stack(
      children: [
        Positioned.fill(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(widget.radius),
            child: AnimatedBuilder(
              animation: _switch,
              builder: (context, _) => TweenAnimationBuilder<double>(
                // The partner lamp fades its own light (600 ms, in LampWidget);
                // the room follows it at the same pace.
                tween: Tween(end: glowFor(widget.partnerState).level),
                duration: animationsOn(context)
                    ? const Duration(milliseconds: 600)
                    : Duration.zero,
                curve: Curves.easeOut,
                builder: (context, partnerLevel, _) => LayoutBuilder(
                  builder: (context, box) => _scene(
                    box.biggest,
                    switchLevel(_switch.value),
                    widget.partnerFaint ? 0.0 : partnerLevel,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _scene(Size s, double myLevel, double partnerLevel) {
    final g = DeskGeometry.of(s, hasCaption: widget.caption != null);
    final partnerTint = glowFor(widget.partnerState).tint;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: RoomPainter(
                geometry: g,
                myLevel: myLevel,
                partnerLevel: partnerLevel,
                partnerColor: lampColor(isMine: false, tint: partnerTint),
              ),
            ),
          ),
        ),
        if (widget.caption != null)
          Positioned(
            left: 16,
            right: 16,
            top: 12,
            child: DefaultTextStyle.merge(
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.bodySmall.copyWith(color: AppColors.mutedOnDark),
              child: widget.caption!,
            ),
          ),
        // Partner first: further back, so my lamp is drawn over it.
        _place(
          g.partnerX,
          g.partnerBaseY,
          g.partnerSize,
          ExcludeSemantics(
            excluding: widget.partnerFaint, // a hint only, nothing to announce
            child: Opacity(
              opacity: widget.partnerFaint ? 0.45 : 1,
              child: LampWidget(
                state: widget.partnerFaint ? null : widget.partnerState,
                isMine: false,
                label: 'Another student',
                size: g.partnerSize,
                breath: widget.breath,
                showLabel: false,
              ),
            ),
          ),
        ),
        _place(
          g.myX,
          g.myBaseY,
          g.mySize,
          Semantics(
            label: myLevel > 0 ? 'Your lamp, lit' : 'Your lamp, out',
            excludeSemantics: true,
            child: RepaintBoundary(
              child: CustomPaint(
                size: Size(g.mySize, g.mySize * 1.15),
                painter: LampPainter(
                  level: myLevel,
                  color: AppColors.lamp,
                  pull: switchPull(_switch.value),
                  breath: myLevel > 0 ? widget.breath : null,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Puts a lamp so that its base (grid y 110 of 115) stands at [baseY].
  Widget _place(double x, double baseY, double size, Widget lamp) => Positioned(
    left: x - size / 2,
    top: baseY - size * 1.10,
    width: size,
    child: lamp,
  );
}

/// Chain position during the switch run: down and back up in the first 30%.
double switchPull(double t) => t >= 0.3 ? 0 : sin(pi * t / 0.3);

/// My lamp's light during the switch run: dark while the chain is pulled,
/// one short filament flicker, then a warm ease-out to full.
double switchLevel(double t) {
  if (t <= 0.25) return 0;
  if (t >= 1) return 1;
  final warm = Curves.easeOut.transform((t - 0.25) / 0.75);
  final flicker = t > 0.34 && t < 0.42; // ~50 ms, once
  return flicker ? warm * 0.35 : warm;
}

/// Where everything sits in a scene of size [s]. Pure maths, unit tested:
/// the lamps must always fit, from the 112 px Home minimum upwards.
class DeskGeometry {
  final Size size;
  final double deskTop; // back edge of the desk
  final double myX, myBaseY, mySize;
  final double partnerX, partnerBaseY, partnerSize;
  const DeskGeometry._(
    this.size,
    this.deskTop,
    this.myX,
    this.myBaseY,
    this.mySize,
    this.partnerX,
    this.partnerBaseY,
    this.partnerSize,
  );

  factory DeskGeometry.of(Size s, {bool hasCaption = false}) {
    final deskH = max(14.0, s.height * 0.16);
    final deskTop = s.height - deskH;
    final top = hasCaption ? 34.0 : 10.0; // room left for the caption
    final myBase = deskTop + deskH * 0.5; // front of the desk
    final partnerBase = deskTop + deskH * 0.15; // further back
    // Lamp height above its base is size * 1.10; cap by width and a max.
    final mySize = max(
      0.0,
      min(min((myBase - top) / 1.10, s.width * 0.42), 180.0),
    );
    return DeskGeometry._(
      s,
      deskTop,
      s.width * 0.36,
      myBase,
      mySize,
      s.width * 0.68,
      partnerBase,
      mySize * 0.78,
    );
  }
}

/// The room behind the lamps: ink walls washed by each lamp's colour, a few
/// stars that fade as the room lights up, and the desk with a lit edge.
class RoomPainter extends CustomPainter {
  final DeskGeometry geometry;
  final double myLevel;
  final double partnerLevel;
  final Color partnerColor;
  const RoomPainter({
    required this.geometry,
    required this.myLevel,
    required this.partnerLevel,
    required this.partnerColor,
  });

  static const _stars = [
    (0.08, 0.10, 1.4),
    (0.24, 0.26, 1.0),
    (0.40, 0.07, 1.2),
    (0.58, 0.20, 1.0),
    (0.80, 0.06, 1.4),
    (0.93, 0.30, 1.1),
    (0.14, 0.46, 1.0),
    (0.86, 0.48, 0.9),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final g = geometry;
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.ink);

    // Stars: fainter as the room fills with light (a lit room hides the sky).
    final starAlpha = 0.28 * (1 - 0.7 * max(myLevel, partnerLevel));
    final star = Paint()..color = AppColors.star.withValues(alpha: starAlpha);
    for (final (x, y, r) in _stars) {
      canvas.drawCircle(Offset(x * size.width, y * size.height), r, star);
    }

    // Each lit lamp washes the wall around it with its colour.
    void wash(double x, double baseY, double lampSize, Color c, double level) {
      if (level <= 0) return;
      final center = Offset(x, baseY - lampSize * 0.62);
      final r = size.width * 0.85;
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              c.withValues(alpha: 0.22 * level),
              c.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: center, radius: r)),
      );
    }

    wash(g.partnerX, g.partnerBaseY, g.partnerSize, partnerColor, partnerLevel);
    wash(g.myX, g.myBaseY, g.mySize, AppColors.lamp, myLevel);

    // The desk: a slightly raised surface with a hairline back edge that
    // catches the light of whichever lamp is on.
    final desk = Rect.fromLTRB(0, g.deskTop, size.width, size.height);
    canvas.drawRect(desk, Paint()..color = AppColors.inkRaised);
    final edgeGlow = Color.lerp(
      AppColors.lineOnDark,
      AppColors.lamp,
      (0.6 * myLevel).clamp(0.0, 1.0),
    )!;
    canvas.drawLine(
      Offset(0, g.deskTop),
      Offset(size.width, g.deskTop),
      Paint()
        ..color = edgeGlow
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(RoomPainter old) =>
      old.myLevel != myLevel ||
      old.partnerLevel != partnerLevel ||
      old.partnerColor != partnerColor ||
      old.geometry.size != geometry.size;
}
