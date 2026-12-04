import 'dart:async';
import 'dart:math' as math;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:flutter/material.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart';
import 'package:motor/motor.dart';
import '../models/history_entry.dart';
import '../theme/app_haptics.dart';
import '../theme/app_icons.dart';
import '../services/auth_service.dart';
import '../services/friends_service.dart';
import '../services/history_service.dart';
import '../services/motion_settings.dart';
import '../services/validators.dart';
import '../theme/app_theme.dart';
import '../widgets/invite_banner.dart';
import 'friends_screen.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

/// The four tabs: Home / Journey / Friends / Profile. IndexedStack keeps
/// each tab alive, so switching tabs does not restart its database listeners.
class MainTabs extends StatefulWidget {
  const MainTabs({super.key});

  @override
  State<MainTabs> createState() => _MainTabsState();
}

class _MainTabsState extends State<MainTabs>
    with SingleTickerProviderStateMixin {
  int _index = 0;

  // A short fade-in when the tab changes, so the page does not just cut.
  // It restarts at 40% (never from invisible), so scrubbing across the bar
  // stays calm. The pages stay alive in the IndexedStack: only opacity moves.
  late final _fade = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 180), value: 1);

  // Friends page (Phase 11): while the tabs are open, an ACCOUNT user with a
  // nickname is "online" and their public summary follows their history.
  StreamSubscription<User?>? _userSub;
  StreamSubscription<List<HistoryEntry>>? _historySub;
  StreamSubscription<Object?>? _onlineSub;
  String? _syncUid;
  List<HistoryEntry>? _history;
  User? _user;

  @override
  void initState() {
    super.initState();
    _userSub = FirebaseAuth.instance.userChanges().listen(_onUser);
  }

  void _onUser(User? u) {
    final ok = u != null &&
        !u.isAnonymous &&
        validateDisplayName(u.displayName) == null;
    if (!ok) {
      _stopSync();
      setState(() => _user = null);
      return;
    }
    _user = u;
    if (_syncUid != u.uid) {
      _stopSync();
      _syncUid = u.uid;
      _onlineSub = stayOnline(u.uid);
      _historySub = watchHistory(u.uid).listen((h) {
        _history = h;
        _publish();
      });
      setState(() {});
    } else {
      _publish(); // nickname changed
    }
  }

  void _publish() {
    final u = _user, h = _history;
    if (u == null || h == null) return;
    publishProfile(
      uid: u.uid,
      name: u.displayName!.trim(),
      sinceMs: u.metadata.creationTime?.millisecondsSinceEpoch ?? 0,
      history: h,
    ).catchError((Object e) => debugPrint('profile not published: $e'));
  }

  void _stopSync() {
    _historySub?.cancel();
    _onlineSub?.cancel();
    _historySub = null;
    _onlineSub = null;
    _syncUid = null;
    _history = null;
  }

  @override
  void dispose() {
    _userSub?.cancel();
    _stopSync();
    _fade.dispose();
    super.dispose();
  }

  void _select(int i) {
    if (i == 3) reloadUser(); // refresh "Verified" each time Profile opens
    if (i != _index && animationsOn(context)) _fade.forward(from: 0.4);
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    final uid = _syncUid;
    return TabsFrame(
      index: _index,
      onSelect: _select,
      child: Stack(children: [
        FadeTransition(
          opacity: _fade,
          child: IndexedStack(index: _index, children: [
            HomeScreen(onOpenJourney: () => _select(1)),
            HistoryScreen(onFindPartner: () => _select(0)),
            const FriendsScreen(),
            const ProfileScreen(),
          ]),
        ),
        // A friend's invite floats over whichever tab is open.
        if (uid != null)
          Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: InviteBanner(key: ValueKey(uid), uid: uid)),
      ]),
    );
  }
}

/// The tab body with the floating [PillNav] over it. extendBody lets the
/// page show around the bar; Scaffold then reports the nav's height
/// (safe-area inset included) as bottom padding, which [tabBottomInset] uses.
class TabsFrame extends StatelessWidget {
  final int index;
  final ValueChanged<int> onSelect;
  final Widget child;
  const TabsFrame(
      {super.key,
      required this.index,
      required this.onSelect,
      required this.child});

  @override
  Widget build(BuildContext context) => Scaffold(
        extendBody: true,
        body: child,
        bottomNavigationBar: PillNav(index: index, onSelect: onSelect),
      );
}

/// Floating "liquid glass" tab bar in the style of iOS 26 (DESIGN.md 21).
///
/// - The bar is real glass: `liquid_glass_renderer` runs a GPU shader that
///   bends, blurs and lights whatever scrolls behind it.
/// - At rest the chosen tab has a soft lamp tint.
/// - While a finger is down, or while the selection travels to another tab,
///   that tint turns into a glass lens that swells, magnifies the icon under
///   it, and squashes with the finger's speed (spring physics from `motor`).
/// - Drag along the bar to scrub; the tab changes when the finger lifts.
///
/// Every tab keeps a screen-reader label and a long-press tooltip. With
/// reduced motion the lens jumps instead of springing.
class PillNav extends StatefulWidget {
  final int index;
  final ValueChanged<int> onSelect;
  const PillNav({super.key, required this.index, required this.onSelect});

  static const _items = [
    (AppIcons.home, 'Home'),
    (AppIcons.journey, 'Journey'),
    (AppIcons.friends, 'Friends'),
    (AppIcons.profile, 'Profile'),
  ];

  static const pillKey = Key('pillNav'); // the bar itself (tests measure it)

  /// Height of the glass bar (icon + label + padding).
  static const barHeight = 60.0;

  @override
  State<PillNav> createState() => _PillNavState();
}

class _PillNavState extends State<PillNav> {
  static const _n = 4; // number of tabs (PillNav._items)
  final _barKey = GlobalKey();
  bool _down = false; // finger on the bar
  bool _dragging = false;
  int? _hoverCell; // cell under the lens while dragging (for the tick)

  /// Lens position: -1 = first tab, 0 = middle, 1 = last.
  late double _x = _alignFor(widget.index);

  static double _alignFor(int i) => i / (_n - 1) * 2 - 1;

  @override
  void didUpdateWidget(PillNav old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index && !_dragging) {
      _x = _alignFor(widget.index);
    }
  }

  /// Finger position -> lens position. The lens is one cell wide, so its
  /// centre can only travel between the first and last cell centres; a
  /// little over-drag at the ends is allowed with resistance (rubber band).
  double _alignAt(Offset global) {
    final box = _barKey.currentContext!.findRenderObject() as RenderBox;
    final rel = (box.globalToLocal(global).dx / box.size.width).clamp(0.0, 1.0);
    const cell = 1 / _n;
    var t = (rel - cell / 2) / (1 - cell); // 0..1 between first/last centre
    if (t < 0) t = -math.min(-t * 0.4, 0.3);
    if (t > 1) t = 1 + math.min((t - 1) * 0.4, 0.3);
    return t * 2 - 1;
  }

  void _pick(int i) {
    if (i != widget.index) AppHaptics.select(); // one tick per real change
    widget.onSelect(i);
  }

  void _dragTo(Offset global) {
    final x = _alignAt(global);
    final cell = (((x + 1) / 2) * (_n - 1)).round().clamp(0, _n - 1);
    if (_dragging && cell != _hoverCell) AppHaptics.select(); // iOS-like tick
    setState(() {
      _x = x;
      _hoverCell = cell;
    });
  }

  /// Finger lifted: settle on the nearest tab, nudged one tab further by a
  /// quick flick in the direction of travel.
  void _endDrag(DragEndDetails d) {
    final box = _barKey.currentContext!.findRenderObject() as RenderBox;
    final rel = ((_x + 1) / 2).clamp(0.0, 1.0);
    final flick = d.velocity.pixelsPerSecond.dx / box.size.width;
    final target =
        ((rel + flick * 0.15).clamp(0.0, 1.0) * (_n - 1)).round().clamp(0, _n - 1);
    setState(() {
      _down = false;
      _dragging = false;
      _hoverCell = null;
      _x = _alignFor(target);
    });
    if (target != widget.index) {
      widget.onSelect(target); // the tick was already given while dragging
    }
  }

  void _release() => setState(() {
        _down = false;
        _dragging = false;
        _hoverCell = null;
        _x = _alignFor(widget.index);
      });

  @override
  Widget build(BuildContext context) {
    final animate = animationsOn(context);
    // All tabs are night pages (DESIGN.md 13-14). On Home the bar sits
    // on the desk (inkRaised), so it is tinted ink; on Journey and Profile
    // the page is ink, so it is tinted with the raised ink.
    final onDesk = widget.index == 0;
    final page = onDesk ? AppColors.inkRaised : AppColors.ink;
    final tint = onDesk ? AppColors.ink : AppColors.inkRaised;
    final target = _alignFor(widget.index);
    // Shaders need Impeller (Android, iOS). The web build gets the package's
    // lightweight look-alike instead of failing.
    const fake = kIsWeb;

    // A soft shadow under the bar lifts it off a flat page (it falls mostly
    // below the bar, so the glass itself stays clear).
    final bar = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppColors.night.withValues(alpha: 0.6),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: LiquidGlass(
        shape: const LiquidRoundedSuperellipse(borderRadius: 30),
        child: SizedBox(
          key: PillNav.pillKey,
          height: PillNav.barHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(key: _barKey, children: [
              for (final (i, (icon, label)) in PillNav._items.indexed)
                Expanded(child: _tab(i, icon, label)),
            ]),
          ),
        ),
      ),
    );

    return DecoratedBox(
      // Page-coloured fade behind the bar: content scrolling under it
      // dissolves towards the page. It stays partly see-through (70%), so the
      // glass has something to bend (DESIGN.md 19).
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            page.withValues(alpha: 0),
            page.withValues(alpha: glassFade),
          ],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 10, 28, 12),
          child: LiquidGlassLayer(
            fake: fake,
            // Night glass: a pane a little LIGHTER than the page behind it
            // (a faint star-white tint over the page's own ink), with a
            // bright rim catching the light from the top-left. Saturation
            // stays near 1: more turns the ink into blue plastic.
            settings: LiquidGlassSettings(
              refractiveIndex: 1.21,
              thickness: 30,
              blur: 8,
              saturation: 1.05,
              lightIntensity: 1.1,
              ambientStrength: .35,
              lightAngle: math.pi / 4,
              glassColor: Color.alphaBlend(
                  AppColors.star.withValues(alpha: 0.09),
                  tint.withValues(alpha: 0.35)),
            ),
            child: GestureDetector(
              onHorizontalDragDown: (d) {
                setState(() => _down = true);
                _dragTo(d.globalPosition);
              },
              onHorizontalDragStart: (_) => setState(() => _dragging = true),
              onHorizontalDragUpdate: (d) => _dragTo(d.globalPosition),
              onHorizontalDragEnd: _endDrag,
              onHorizontalDragCancel: _release,
              // Where the lens is: springy while free, tight under the
              // finger; no motion at all when motion is reduced.
              child: VelocityMotionBuilder(
                converter: const SingleMotionConverter(),
                value: _x,
                motion: !animate
                    ? const Motion.none()
                    : _dragging
                        ? const Motion.interactiveSpring(snapToEnd: true)
                        : const Motion.bouncySpring(snapToEnd: true),
                builder: (context, x, velocity, child) {
                  // 0 = flat tint, 1 = full glass lens. Glass while pressed
                  // or while the lens is still travelling to its tab.
                  final glassy = _down || (x - target).abs() > 0.3;
                  return SingleMotionBuilder(
                    motion: animate
                        ? const Motion.snappySpring(
                            snapToEnd: true,
                            duration: Duration(milliseconds: 300))
                        : const Motion.none(),
                    value: glassy ? 1.0 : 0.0,
                    builder: (context, t, child) => Stack(
                      clipBehavior: Clip.none,
                      children: [
                        if (t < 1)
                          _Lens(
                            x: x,
                            velocity: animate ? velocity : 0,
                            swell: t,
                            child: Opacity(
                              opacity: (1 - t * 5).clamp(0.0, 1.0),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: AppColors.lampSoft,
                                  borderRadius: BorderRadius.circular(64),
                                ),
                                child: const SizedBox.expand(),
                              ),
                            ),
                          ),
                        child!,
                        if (t > 0)
                          _Lens(
                            x: x,
                            velocity: animate ? velocity : 0,
                            swell: t,
                            // The lens itself: clear, bright, a touch of
                            // rainbow at the rim, and a glow under the finger.
                            child: LiquidGlass.withOwnLayer(
                              fake: fake,
                              settings: LiquidGlassSettings(
                                visibility: t,
                                glassColor:
                                    AppColors.star.withValues(alpha: 0.10),
                                saturation: 1.05,
                                refractiveIndex: 1.15,
                                thickness: 20,
                                lightIntensity: 2,
                                chromaticAberration: .3,
                                blur: 0,
                              ),
                              shape: const LiquidRoundedSuperellipse(
                                  borderRadius: 64),
                              child: GlassGlow(
                                glowColor:
                                    AppColors.lamp.withValues(alpha: 0.25),
                                child: const SizedBox.expand(),
                              ),
                            ),
                          ),
                      ],
                    ),
                    child: child,
                  );
                },
                child: bar,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// One tab: icon over a small label, like the iPhone tab bar. The whole
  /// cell is the touch target (>= 48 dp tall).
  Widget _tab(int i, AppIcon icon, String label) {
    final on = i == (_hoverCell ?? widget.index);
    final color = on ? AppColors.star : AppColors.mutedOnDark;
    return Semantics(
      button: true,
      selected: i == widget.index,
      label: '$label tab',
      onTap: () => _pick(i), // screen readers
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true, // the label above says it once
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _pick(i),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              PhosphorIcon(icon, color: color, size: 24),
              const SizedBox(height: 2),
              Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textScaler: MediaQuery.textScalerOf(context)
                      .clamp(maxScaleFactor: 1.3), // stays inside the bar
                  style: AppText.caption.copyWith(
                      color: color,
                      fontSize: 11,
                      fontWeight: on ? FontWeight.w600 : FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Places the lens over its tab: one cell wide at position [x] (-1..1),
/// growing by up to 14 px on every side as it turns to glass ([swell]),
/// and squashed along the direction of travel by its [velocity] (jelly).
class _Lens extends StatelessWidget {
  final double x;
  final double velocity;
  final double swell;
  final Widget child;
  const _Lens(
      {required this.x,
      required this.velocity,
      required this.swell,
      required this.child});

  @override
  Widget build(BuildContext context) {
    final grow = 14 * swell;
    // Squash along x and stretch along y with speed, capped so it stays
    // a lens (DESIGN.md 21).
    final k = (velocity.abs() / 10).clamp(0.0, 1.0) * 0.8;
    final sx = (1 - k * 0.5), sy = (1 + k * 0.3);
    return Positioned.fill(
      left: 4,
      right: 4,
      top: 4,
      bottom: 4,
      child: FractionallySizedBox(
        widthFactor: 1 / _PillNavState._n,
        alignment: Alignment(x, 0),
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: -grow,
            right: -grow,
            top: -grow,
            bottom: -grow,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.diagonal3Values(sx, sy, 1),
              child: child,
            ),
          ),
        ]),
      ),
    );
  }
}

/// How opaque the page fade behind the glass bar gets at the bottom.
const glassFade = 0.7;
