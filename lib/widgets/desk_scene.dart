import 'dart:math';
import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/material.dart';
import '../services/glow_logic.dart';
import '../services/motion_settings.dart';
import '../services/streak_logic.dart';
import '../services/weather_logic.dart';
import '../theme/app_haptics.dart';
import '../theme/app_theme.dart';
import 'lamp.dart';
import 'ui.dart';
import 'window_weather.dart';

/// Hero tag of the room shared by Welcome, Home, Waiting, Session, Summary.
const roomHeroTag = 'study-room';

/// "Room light" (DESIGN.md 12): a night desk seen from the side. My lamp
/// stands in front, my partner's a little further back. When a lamp is lit,
/// its colour washes over the whole room and the stars outside fade, so the
/// light IS the interface: a lit room means someone is studying.
///
/// Two ways to drive my lamp:
/// - [myState] null (Home, Welcome): my lamp starts out and
///   [DeskSceneState.switchOn] pulls its chain and lights it (the moment of
///   committing to study).
/// - [myState] given (Waiting, Session, Summary): my lamp follows that
///   status, exactly like the partner's ("studying"/"break"/anything else =
///   out), fading over 600 ms.
/// Nothing here repeats on its own except the breathing glow, and only when
/// [breath] is given.
class DeskScene extends StatefulWidget {
  final String? myState; // null = switch mode (see above)
  final String? partnerState; // "studying"/"break"/"ended"; null = empty seat
  final String partnerName; // for the screen reader only
  final bool partnerFaint; // Home: only a hint of a partner who may come
  final Animation<double>? breath; // null = static glow
  final Widget? caption; // small text at the top of the scene
  final Widget? overlay; // centred above the desk, between the lamps (3-2-1)
  /// Session: the pool of light on the desk between the lamps shrinks with
  /// the time left in the phase (1 = phase just started). Null = no pool.
  final double? poolFraction;
  final double radius;

  /// Live streak (DESIGN.md 18): each side's streak in days puts things in
  /// the room (roomItems). 0 = an empty desk.
  final int myStreak;
  final int partnerStreak;

  /// Shares the room between screens with a Hero (one per screen only).
  final bool hero;

  /// Home: makes my unlit lamp interactive. Pulling its chain down (drag) or
  /// tapping the lamp calls this; the caller then runs [DeskSceneState.switchOn]
  /// (the same path as the "Light your lamp" button, which always stays as
  /// the one-tap alternative to dragging).
  final VoidCallback? onLight;

  /// Session: the weather in the shared window (DESIGN.md 24); null = the
  /// plain night sky. [serverOffset] lets it follow the shared server clock.
  final Sky? sky;
  final Duration serverOffset;

  /// Home, "lamps lit now" (DESIGN.md 25): a small note on the wall left of
  /// the window, and [distantLamps] warm lights far away in the window (one
  /// per student studying right now, at most 12).
  final Widget? wallNote;
  final int distantLamps;
  const DeskScene({
    super.key,
    this.wallNote,
    this.distantLamps = 0,
    this.sky,
    this.serverOffset = Duration.zero,
    this.onLight,
    this.myState,
    this.partnerState,
    this.partnerName = 'Another student',
    this.partnerFaint = false,
    this.breath,
    this.caption,
    this.overlay,
    this.poolFraction,
    this.radius = 0,
    this.myStreak = 0,
    this.partnerStreak = 0,
    this.hero = false,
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

  // How far the user's finger has pulled the chain (0..1), see [onLight].
  double _drag = 0;

  /// Finger travel for a full pull, and how far counts as "pulled".
  static const dragTravel = 56.0;
  static const pullThreshold = 0.6;

  /// Pulls the chain and lights my lamp. Completes when the light is full;
  /// with motion off the lamp is simply on at once. Calling it again while
  /// it runs skips to the end (a tap never has to wait out the animation).
  /// After a finger pull the chain is already down, so the run starts where
  /// the chain springs back up.
  Future<void> switchOn() async {
    if (_switch.isAnimating || _switch.value > 0) {
      _switch.value = 1;
      return;
    }
    AppHaptics.switchOn(); // one haptic, on the action that commits
    final pulledByHand = _drag > 0;
    setState(() => _drag = 0);
    if (!animationsOn(context)) {
      _switch.value = 1;
      return;
    }
    if (pulledByHand) _switch.value = 0.2; // chain on its way back up
    await _switch.forward().orCancel.catchError((_) {});
  }

  /// Lamp back off (e.g. after returning from the waiting screen).
  void reset() {
    if (mounted) setState(() => _drag = 0);
    if (mounted) _switch.value = 0;
  }

  bool get _pullable =>
      widget.onLight != null && widget.myState == null && _switch.value == 0;

  void _dragUpdate(DragUpdateDetails d) {
    if (!_pullable) return;
    setState(() => _drag = (_drag + d.delta.dy / dragTravel).clamp(0.0, 1.0));
  }

  void _dragEnd(DragEndDetails _) {
    if (!_pullable) return;
    if (_drag >= pullThreshold) {
      widget.onLight!(); // commits; the caller runs switchOn()
    } else {
      setState(() => _drag = 0); // not far enough: the chain goes back up
    }
  }

  @override
  void dispose() {
    _switch.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fade = animationsOn(context)
        ? const Duration(milliseconds: 600)
        : Duration.zero;
    final controlled = widget.myState != null;
    // A Stack whose only child is Positioned reports no intrinsic height, so
    // the scene can live inside FillScroll's IntrinsicHeight (see Home).
    final room = ClipRRect(
      borderRadius: BorderRadius.circular(widget.radius),
      // The lamps fade their own light (600 ms, in LampWidget); the
      // room follows them at the same pace.
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: glowFor(widget.myState).level),
        duration: fade,
        curve: Curves.easeOut,
        builder: (context, myStateLevel, _) => TweenAnimationBuilder<double>(
          tween: Tween(end: glowFor(widget.partnerState).level),
          duration: fade,
          curve: Curves.easeOut,
          builder: (context, partnerLevel, _) => AnimatedBuilder(
            animation: _switch,
            builder: (context, _) => LayoutBuilder(
              builder: (context, box) => _scene(
                box.biggest,
                controlled ? myStateLevel : switchLevel(_switch.value),
                widget.partnerFaint ? 0.0 : partnerLevel,
              ),
            ),
          ),
        ),
      ),
    );
    return Stack(
      children: [
        Positioned.fill(
          // One continuous room (DESIGN.md 19): the same Hero tag on every
          // screen of the flow, so moving Home -> Waiting -> Session ->
          // Summary carries the room instead of cutting to a new picture.
          // With motion off the screens simply change (no flight).
          child: widget.hero
              ? HeroMode(
                  enabled: animationsOn(context),
                  child: Hero(tag: roomHeroTag, child: room),
                )
              : room,
        ),
      ],
    );
  }

  Widget _scene(Size s, double myLevel, double partnerLevel) {
    final g = DeskGeometry.of(s, hasCaption: widget.caption != null);
    final partnerTint = glowFor(widget.partnerState).tint;
    final myTint = widget.myState == null
        ? GlowTint.warm
        : glowFor(widget.myState).tint;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: RoomPainter(
                geometry: g,
                myLevel: myLevel,
                myColor: lampColor(isMine: true, tint: myTint),
                partnerLevel: partnerLevel,
                partnerColor: lampColor(isMine: false, tint: partnerTint),
                myItems: roomItems(widget.myStreak),
                partnerItems: widget.partnerFaint
                    ? const {}
                    : roomItems(widget.partnerStreak),
              ),
            ),
          ),
        ),
        if (widget.distantLamps > 0 && g.window != null)
          Positioned.fromRect(
            rect: g.window!,
            child: ExcludeSemantics(
              child: CustomPaint(
                painter: _DistantLamps(min(widget.distantLamps, 12)),
              ),
            ),
          ),
        if (widget.wallNote != null && g.window != null && g.window!.left > 120)
          Positioned(
            left: 20,
            top: g.window!.top + 4,
            width: g.window!.left - 40,
            child: DefaultTextStyle.merge(
              style: AppText.caption.copyWith(color: AppColors.mutedOnDark),
              child: widget.wallNote!,
            ),
          ),
        if (widget.sky != null && g.window != null)
          Positioned.fromRect(
            rect: g.window!,
            child: ExcludeSemantics(
              child: RepaintBoundary(
                child: WindowWeather(
                  sky: widget.sky!,
                  serverOffset: widget.serverOffset,
                ),
              ),
            ),
          ),
        if (widget.poolFraction != null)
          Positioned.fill(
            child: ExcludeSemantics(
              child: RepaintBoundary(
                child: _DeskPool(
                  g,
                  widget.poolFraction!,
                  myLevel,
                  lampColor(isMine: true, tint: myTint),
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
                label: widget.partnerName,
                size: g.partnerSize,
                breath: widget.breath,
                showLabel: false,
                brass:
                    !widget.partnerFaint &&
                    roomItems(
                      widget.partnerStreak,
                    ).contains(RoomItem.brassLamp),
              ),
            ),
          ),
        ),
        _place(
          g.myX,
          g.myBaseY,
          g.mySize,
          widget.myState != null
              ? LampWidget(
                  state: widget.myState,
                  isMine: true,
                  label: 'You',
                  size: g.mySize,
                  breath: widget.breath,
                  showLabel: false,
                  brass: roomItems(
                    widget.myStreak,
                  ).contains(RoomItem.brassLamp),
                )
              : Semantics(
                  label: myLevel > 0 ? 'Your lamp, lit' : 'Your lamp, out',
                  // Screen readers: the lamp is a button that does the same
                  // as "Light your lamp" (no dragging needed).
                  button: _pullable,
                  onTap: _pullable ? widget.onLight : null,
                  hint: _pullable ? 'Lights your lamp' : null,
                  excludeSemantics: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _pullable ? widget.onLight : null,
                    onVerticalDragUpdate: _pullable ? _dragUpdate : null,
                    onVerticalDragEnd: _pullable ? _dragEnd : null,
                    child: RepaintBoundary(
                      child: CustomPaint(
                        size: Size(g.mySize, g.mySize * 1.15),
                        painter: LampPainter(
                          level: myLevel,
                          color: AppColors.lamp,
                          brass: roomItems(
                            widget.myStreak,
                          ).contains(RoomItem.brassLamp),
                          pull: max(switchPull(_switch.value), _drag),
                          breath: myLevel > 0 ? widget.breath : null,
                        ),
                      ),
                    ),
                  ),
                ),
        ),
        // "Pull" next to the chain bead, only while the lamp can be pulled.
        if (_pullable && g.mySize >= 72)
          Positioned(
            left: g.myX + g.mySize * 0.16 + 8,
            top: g.myBaseY - g.mySize * 1.10 + g.mySize * 0.60,
            child: ExcludeSemantics(
              child: Text(
                'pull',
                style: AppText.caption.copyWith(color: AppColors.mutedOnDark),
              ),
            ),
          ),
        if (widget.overlay != null)
          Positioned(
            left: g.myX,
            width: g.partnerX - g.myX,
            top: 0,
            bottom: s.height - g.deskTop,
            child: Center(child: widget.overlay),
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

/// Star birth (DESIGN.md 7.3 and 16): where the new star is at time [t]
/// (0..1). It starts in the pool of light on the desk between the lamps and
/// rises on a gentle curve into the room's window (or the top right corner
/// when the wall has no window). Pure maths, unit tested.
Offset starPath(DeskGeometry g, double t) {
  final s = g.size;
  final start = Offset(
    (g.myX + g.partnerX) / 2,
    g.deskTop + (s.height - g.deskTop) * 0.35,
  );
  final end = g.window?.center ?? Offset(s.width * 0.86, s.height * 0.16);
  final control = Offset(start.dx, end.dy); // up first, then across
  final e = Curves.easeInOutCubic.transform(t.clamp(0.0, 1.0));
  final a = Offset.lerp(start, control, e)!;
  final b = Offset.lerp(control, end, e)!;
  return Offset.lerp(a, b, e)!; // quadratic Bezier
}

/// Draws the star of [starPath] over a [DeskScene] of the same size.
/// [lit]: a finished session gives a bright star with an amber glow, an
/// ended-early one a small dim star (as in the Profile night sky).
class StarBirth extends StatelessWidget {
  final Animation<double> progress; // 0 = not born, 1 = resting in window
  final bool lit;
  final bool twin; // shared flame: nobody left, so two stars rise together
  final bool hasCaption;
  const StarBirth({
    super.key,
    required this.progress,
    required this.lit,
    this.twin = false,
    this.hasCaption = false,
  });

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, box) => CustomPaint(
          size: box.biggest,
          painter: _StarPainter(
            DeskGeometry.of(box.biggest, hasCaption: hasCaption),
            progress,
            lit,
            twin,
          ),
        ),
      ),
    ),
  );
}

class _StarPainter extends CustomPainter {
  final DeskGeometry g;
  final Animation<double> t;
  final bool lit;
  final bool twin;
  _StarPainter(this.g, this.t, this.lit, this.twin) : super(repaint: t);

  @override
  void paint(Canvas canvas, Size size) {
    final v = t.value;
    if (v <= 0) return;
    if (!twin) return _star(canvas, starPath(g, v), v);
    // Twin star: two stars rise side by side and settle close together,
    // joined by a thread of light (the partners' lamps, both steady).
    final c = starPath(g, v);
    final apart = 24 - 14 * v; // they draw closer as they rise
    final a = c + Offset(-apart / 2, 2), b = c + Offset(apart / 2, -2);
    canvas.drawLine(
      a,
      b,
      Paint()
        ..color = AppColors.lamp.withValues(alpha: 0.5)
        ..strokeWidth = 1,
    );
    _star(canvas, a, v);
    _star(canvas, b, v, color: AppColors.seaglass);
  }

  void _star(Canvas canvas, Offset c, double v, {Color? color}) {
    // Big soft glow while it rises, settling to the night-sky star size.
    double lerp(double a, double b) => a + (b - a) * v;
    final glow = lit ? lerp(26, 7) : lerp(16, 3);
    final core = lit ? lerp(5, 2.2) : lerp(3, 1.2);
    final tint = lit ? (color ?? AppColors.lamp) : AppColors.mutedOnDark;
    canvas.drawCircle(
      c,
      glow,
      Paint()
        ..shader = RadialGradient(
          colors: [
            tint.withValues(alpha: lit ? lerp(0.7, 0.35) : 0.3),
            tint.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: glow)),
    );
    canvas.drawCircle(
      c,
      core,
      Paint()
        ..color = lit
            ? AppColors.star
            : AppColors.mutedOnDark.withValues(alpha: 0.8),
    );
  }

  @override
  bool shouldRepaint(_StarPainter old) =>
      old.lit != lit || old.twin != twin || old.g.size != g.size || old.t != t;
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

/// Name (up to two lines; the space is always reserved so both chips line
/// up) and status chip, for one side of [DeskLabels].
class DeskLabel extends StatelessWidget {
  final String name;
  final String? chipState; // "studying" / "break" / "ended"; null = no chip
  final String? intent; // "Revise", "Code"... (DESIGN.md 16); null = none
  const DeskLabel(this.name, this.chipState, {super.key, this.intent});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Stack(
        alignment: Alignment.topCenter,
        children: [
          const Opacity(opacity: 0, child: Text('.\n.', style: AppText.label)),
          Text(
            name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppText.label,
          ),
        ],
      ),
      // One caption line, always reserved, so both chips stay level whether
      // or not each side chose what they are working on.
      Text(
        intent ?? ' ',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppText.caption.copyWith(color: mutedOf(context)),
      ),
      const SizedBox(height: 6),
      FittedBox(fit: BoxFit.scaleDown, child: statusChipFor(chipState)),
    ],
  );
}

/// Labels (name + status chip) centred under each lamp of a [DeskScene] of
/// the same width, so "You" and the partner line up with their own lamp.
/// Each label gets the same width, never wider than the gap between lamps.
class DeskLabels extends StatelessWidget {
  final Widget mine;
  final Widget partner;
  const DeskLabels({super.key, required this.mine, required this.partner});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = box.maxWidth;
      final gap = (DeskGeometry.partnerXf - DeskGeometry.myXf) * w;
      final lw = min(128.0, gap - 8);
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: max(0.0, DeskGeometry.myXf * w - lw / 2)),
          SizedBox(width: lw, child: mine),
          SizedBox(width: gap - lw),
          SizedBox(width: lw, child: partner),
        ],
      );
    },
  );
}

/// Where everything sits in a scene of size [s]. Pure maths, unit tested:
/// the lamps must always fit, from the 112 px Home minimum upwards.
class DeskGeometry {
  /// Lamp centres as a fraction of the width (also used by [DeskLabels]).
  static const myXf = 0.36, partnerXf = 0.68;

  final Size size;
  final double deskTop; // back edge of the desk
  final double myX, myBaseY, mySize;
  final double partnerX, partnerBaseY, partnerSize;
  final double top; // first y free for drawing (below the caption)
  const DeskGeometry._(
    this.size,
    this.deskTop,
    this.myX,
    this.myBaseY,
    this.mySize,
    this.partnerX,
    this.partnerBaseY,
    this.partnerSize,
    this.top,
  );

  /// The window on the wall, top right, above both lamp shades (the shade
  /// starts at grid y 24 of the lamp). Null when there is not enough wall
  /// (e.g. the small Home room on a short phone).
  Rect? get window {
    final shadeTop = min(
      myBaseY - mySize * (1.10 - 0.24),
      partnerBaseY - partnerSize * (1.10 - 0.24),
    );
    final bottom = shadeTop - 16;
    final height = bottom - (top + 6);
    if (height < 48) return null;
    final width = min(size.width * 0.30, height * 1.1);
    if (width < 44) return null;
    final right = size.width * 0.92;
    return Rect.fromLTRB(
      right - width,
      bottom - min(height, width * 1.25),
      right,
      bottom,
    );
  }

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
      s.width * myXf,
      myBase,
      mySize,
      s.width * partnerXf,
      partnerBase,
      mySize * 0.78,
      top,
    );
  }
}

/// The room behind the lamps: ink walls washed by each lamp's colour, a
/// window with the night sky in it, and the desk with a lit edge.
class RoomPainter extends CustomPainter {
  final DeskGeometry geometry;
  final double myLevel;
  final Color myColor; // amber, or the cooler tone on a break
  final double partnerLevel;
  final Color partnerColor;
  // Live streak (DESIGN.md 18): what each streak has put in the room.
  final Set<RoomItem> myItems;
  final Set<RoomItem> partnerItems;
  const RoomPainter({
    required this.geometry,
    required this.myLevel,
    required this.myColor,
    required this.partnerLevel,
    required this.partnerColor,
    this.myItems = const {},
    this.partnerItems = const {},
  });

  // Star positions as fractions of the window.
  static const _stars = [
    (0.14, 0.18, 1.2),
    (0.38, 0.62, 1.0),
    (0.22, 0.80, 0.9),
    (0.58, 0.14, 1.0),
    (0.86, 0.70, 1.1),
    (0.44, 0.34, 0.8),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final g = geometry;
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.ink);
    final window = g.window;
    if (window != null) _window(canvas, window);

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
    wash(g.myX, g.myBaseY, g.mySize, myColor, myLevel);

    // The desk: a slightly raised surface with a hairline back edge that
    // catches the light of whichever lamp is on.
    final desk = Rect.fromLTRB(0, g.deskTop, size.width, size.height);
    canvas.drawRect(desk, Paint()..color = AppColors.inkRaised);
    final edgeGlow = Color.lerp(
      AppColors.lineOnDark,
      myColor,
      (0.6 * myLevel).clamp(0.0, 1.0),
    )!;
    canvas.drawLine(
      Offset(0, g.deskTop),
      Offset(size.width, g.deskTop),
      Paint()
        ..color = edgeGlow
        ..strokeWidth = 1,
    );

    // Live streak: my things to the left of my lamp, my partner's to the
    // right of theirs. Sizes follow each lamp, so they fit every scene.
    final s = g.mySize, ps = g.partnerSize;
    if (myItems.contains(RoomItem.shelf)) _shelf(canvas, s);
    if (myItems.contains(RoomItem.tea)) {
      _tea(canvas, Offset(g.myX - s * 0.55, g.myBaseY), s);
    }
    if (myItems.contains(RoomItem.plant)) {
      _plant(
        canvas,
        Offset(max(s * 0.1, g.myX - s * 0.85), g.myBaseY),
        s,
        grown: myItems.contains(RoomItem.shelf),
      );
    }
    if (partnerItems.contains(RoomItem.tea)) {
      _tea(canvas, Offset(g.partnerX + ps * 0.6, g.partnerBaseY), ps);
    }
    if (partnerItems.contains(RoomItem.plant)) {
      _plant(
        canvas,
        Offset(
          min(size.width - ps * 0.1, g.partnerX + ps * 0.95),
          g.partnerBaseY,
        ),
        ps,
        grown: partnerItems.contains(RoomItem.shelf),
      );
    }
  }

  /// Streak day 1: a cup of tea with a little steam, standing on the desk.
  void _tea(Canvas canvas, Offset base, double s) {
    final w = s * 0.12, h = s * 0.10;
    final cup = RRect.fromLTRBR(
      base.dx - w / 2,
      base.dy - h,
      base.dx + w / 2,
      base.dy,
      Radius.circular(w * 0.2),
    );
    canvas.drawRRect(cup, Paint()..color = AppColors.mutedOnDark);
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(base.dx + w / 2, base.dy - h / 2),
        radius: h * 0.28,
      ),
      -pi / 2,
      pi,
      false,
      Paint()
        ..color = AppColors.mutedOnDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1.0, s * 0.012),
    );
    final steam = Paint()
      ..color = AppColors.star.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(1.0, s * 0.01)
      ..strokeCap = StrokeCap.round;
    for (final dx in [-w * 0.18, w * 0.18]) {
      final x = base.dx + dx, y = base.dy - h - s * 0.02;
      canvas.drawPath(
        Path()
          ..moveTo(x, y)
          ..quadraticBezierTo(x - s * 0.025, y - s * 0.04, x, y - s * 0.07)
          ..quadraticBezierTo(x + s * 0.025, y - s * 0.1, x, y - s * 0.13),
        steam,
      );
    }
  }

  /// Day 3: a small plant in a clay pot; from day 7 it has grown.
  void _plant(Canvas canvas, Offset base, double s, {required bool grown}) {
    final k = grown ? 1.45 : 1.0;
    final pw = s * 0.13 * k, ph = s * 0.11 * k;
    canvas.drawPath(
      Path()
        ..moveTo(base.dx - pw / 2, base.dy - ph)
        ..lineTo(base.dx + pw / 2, base.dy - ph)
        ..lineTo(base.dx + pw * 0.36, base.dy)
        ..lineTo(base.dx - pw * 0.36, base.dy)
        ..close(),
      Paint()..color = Color.lerp(AppColors.inkRaised, AppColors.lamp, 0.45)!,
    );
    final leaf = Paint()..color = AppColors.success.withValues(alpha: 0.85);
    final top = Offset(base.dx, base.dy - ph);
    for (final (angle, len) in [
      (-0.9, 0.16),
      (-0.3, 0.2),
      (0.35, 0.18),
      (0.95, 0.14),
      if (grown) (0.0, 0.26),
    ]) {
      canvas.save();
      canvas.translate(top.dx, top.dy);
      canvas.rotate(angle);
      final l = s * len * k;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(0, -l / 2), width: l * 0.38, height: l),
        leaf,
      );
      canvas.restore();
    }
  }

  /// Day 7: a wall shelf of books to the left of my lamp.
  void _shelf(Canvas canvas, double s) {
    final g = geometry;
    // On the wall to the left of my lamp, at the height of its shade.
    final y = g.myBaseY - s * 0.92;
    final bookH = s * 0.16;
    if (y - bookH < g.top + 4) return; // no room on this wall
    final x0 = g.size.width * 0.03,
        x1 = g.myX - s * 0.32; // ends before the shade
    if (x1 - x0 < s * 0.25) return; // too narrow here
    canvas.drawLine(
      Offset(x0, y),
      Offset(x1, y),
      Paint()
        ..color = AppColors.mutedOnDark.withValues(alpha: 0.6)
        ..strokeWidth = max(1.5, s * 0.015),
    );
    final colours = [
      AppColors.seaglass,
      AppColors.lamp,
      AppColors.mutedOnDark,
      AppColors.star,
      AppColors.seaglass,
    ];
    var x = x0 + s * 0.04;
    for (var i = 0; i < colours.length && x < x1 - s * 0.05; i++) {
      final w = s * (0.045 + 0.012 * (i % 2));
      final h = bookH * (0.75 + 0.25 * ((i * 7) % 3) / 2);
      canvas.drawRRect(
        RRect.fromLTRBR(x, y - h, x + w, y, const Radius.circular(1.5)),
        Paint()..color = colours[i].withValues(alpha: 0.7),
      );
      x += w + s * 0.012;
    }
  }

  /// A window on the wall: the night sky (stars, a crescent moon) is only
  /// seen through it, so the scene reads as a room, not as open sky. The
  /// sky fades a little as the room fills with lamp light.
  void _window(Canvas canvas, Rect w) {
    final glass = RRect.fromRectAndRadius(w, const Radius.circular(6));
    canvas.drawRRect(glass, Paint()..color = AppColors.night);
    final sky = 1 - 0.6 * max(myLevel, partnerLevel);
    canvas.save();
    canvas.clipRRect(glass);
    final star = Paint()..color = AppColors.star.withValues(alpha: 0.5 * sky);
    for (final (x, y, r) in _stars) {
      canvas.drawCircle(
        Offset(w.left + x * w.width, w.top + y * w.height),
        r,
        star,
      );
    }
    // Crescent: a disc minus a slightly shifted disc.
    final r = min(w.width, w.height) * 0.12;
    final c = Offset(w.left + w.width * 0.74, w.top + w.height * 0.32);
    final moon = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: c, radius: r)),
      Path()..addOval(
        Rect.fromCircle(center: c + Offset(-r * 0.45, -r * 0.2), radius: r),
      ),
    );
    canvas.drawPath(
      moon,
      Paint()..color = AppColors.star.withValues(alpha: 0.8 * sky),
    );
    // Day 30: city lights below the sky, small windows lit in amber.
    if (myItems.contains(RoomItem.city)) {
      final unit = w.width / 9;
      for (var i = 0; i < 9; i++) {
        final bh = w.height * (0.2 + 0.18 * ((i * 5) % 4) / 3);
        final r = Rect.fromLTWH(w.left + i * unit, w.bottom - bh, unit - 1, bh);
        canvas.drawRect(r, Paint()..color = AppColors.inkRaised);
        if (i.isEven) {
          canvas.drawRect(
            Rect.fromLTWH(
              r.left + unit * 0.3,
              r.top + bh * 0.25,
              unit * 0.3,
              unit * 0.3,
            ),
            Paint()..color = AppColors.lamp.withValues(alpha: 0.8),
          );
        }
      }
    }
    canvas.restore();
    // Frame, cross bars and sill.
    final frame = Paint()
      ..color = AppColors.mutedOnDark.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRRect(glass, frame);
    final bar = Paint()
      ..color = AppColors.mutedOnDark.withValues(alpha: 0.35)
      ..strokeWidth = 1.5;
    canvas.drawLine(w.topCenter, w.bottomCenter, bar);
    canvas.drawLine(w.centerLeft, w.centerRight, bar);
    canvas.drawLine(
      Offset(w.left - 4, w.bottom + 3),
      Offset(w.right + 4, w.bottom + 3),
      frame..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(RoomPainter old) =>
      old.myLevel != myLevel ||
      old.myColor != myColor ||
      old.partnerLevel != partnerLevel ||
      old.partnerColor != partnerColor ||
      !setEquals(old.myItems, myItems) ||
      !setEquals(old.partnerItems, partnerItems) ||
      old.geometry.size != geometry.size;
}

/// Session: the shared pool of light on the desk between the two lamps. Its
/// width is the part of the phase still left, so it shrinks as time passes
/// (the old PoolOfLight, now lying on the desk). It glides over each second,
/// or jumps when motion is reduced. Decorative: the progress line under the
/// scene carries the screen-reader text.
class _DeskPool extends StatelessWidget {
  final DeskGeometry geometry;
  final double fraction;
  final double level;
  final Color color;
  const _DeskPool(this.geometry, this.fraction, this.level, this.color);

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: fraction.clamp(0.0, 1.0)),
    duration: animationsOn(context)
        ? const Duration(seconds: 1)
        : Duration.zero,
    builder: (context, f, _) =>
        CustomPaint(painter: _DeskPoolPainter(geometry, f, level, color)),
  );
}

class _DeskPoolPainter extends CustomPainter {
  final DeskGeometry g;
  final double fraction, level;
  final Color color;
  const _DeskPoolPainter(this.g, this.fraction, this.level, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    if (level <= 0 || fraction <= 0) return;
    final cx = (g.myX + g.partnerX) / 2;
    final rx = (g.partnerX - g.myX) * 0.9 * fraction;
    final ry = 3 + (size.height - g.deskTop) * 0.22 * fraction;
    canvas.save();
    canvas.translate(cx, g.deskTop + (size.height - g.deskTop) * 0.35);
    canvas.scale(max(rx, 0.01), ry);
    canvas.drawCircle(
      Offset.zero,
      1,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: 0.55 * level),
            color.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: 1)),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DeskPoolPainter old) =>
      old.fraction != fraction ||
      old.level != level ||
      old.color != color ||
      old.g.size != g.size;
}

/// "Lamps lit now" in the window (DESIGN.md 25): a low skyline far away with
/// one small warm window lit for each student studying right now.
class _DistantLamps extends CustomPainter {
  final int count; // 1..12
  const _DistantLamps(this.count);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRRect(
      RRect.fromRectAndRadius(
        (Offset.zero & size).deflate(1.5),
        const Radius.circular(5),
      ),
    );
    // Skyline: 6 blocks of different heights along the bottom.
    final unit = size.width / 6;
    final block = Paint()..color = AppColors.inkRaised.withValues(alpha: 0.9);
    for (var i = 0; i < 6; i++) {
      final h = size.height * (0.12 + 0.06 * ((i * 7) % 3));
      canvas.drawRect(
        Rect.fromLTWH(i * unit, size.height - h, unit - 1, h),
        block,
      );
    }
    // Lit windows: two per block, left to right, each with a soft glow.
    for (var k = 0; k < count; k++) {
      final i = k ~/ 2, col = k % 2;
      final p = Offset(
        i * unit + unit * (0.3 + 0.4 * col),
        size.height - size.height * 0.07,
      );
      canvas.drawCircle(
        p,
        5,
        Paint()
          ..shader = RadialGradient(
            colors: [
              AppColors.lamp.withValues(alpha: 0.5),
              AppColors.lamp.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: p, radius: 5)),
      );
      canvas.drawRect(
        Rect.fromCenter(center: p, width: 2.4, height: 2.4),
        Paint()..color = AppColors.lamp,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DistantLamps old) => old.count != count;
}
