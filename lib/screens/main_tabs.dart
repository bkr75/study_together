import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import '../theme/app_haptics.dart';
import '../theme/app_icons.dart';
import '../services/auth_service.dart';
import '../services/motion_settings.dart';
import '../theme/app_theme.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

/// The three tabs: Home / Journey / Profile. IndexedStack keeps each tab
/// alive, so switching tabs does not restart its database listeners.
class MainTabs extends StatefulWidget {
  const MainTabs({super.key});

  @override
  State<MainTabs> createState() => _MainTabsState();
}

class _MainTabsState extends State<MainTabs>
    with SingleTickerProviderStateMixin {
  int _index = 0;

  // A short fade-in when the tab changes, so the page does not just cut.
  // It restarts at 40% (never from invisible), so scrubbing across the pill
  // stays calm. The pages stay alive in the IndexedStack: only opacity moves.
  late final _fade = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 180), value: 1);

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  void _select(int i) {
    if (i == 2) reloadUser(); // refresh "Verified" each time Profile opens
    if (i != _index && animationsOn(context)) _fade.forward(from: 0.4);
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    return TabsFrame(
      index: _index,
      onSelect: _select,
      child: FadeTransition(
        opacity: _fade,
        child: IndexedStack(index: _index, children: [
          HomeScreen(onOpenJourney: () => _select(1)),
          HistoryScreen(onFindPartner: () => _select(0)),
          const ProfileScreen(),
        ]),
      ),
    );
  }
}

/// The tab body with the floating [PillNav] over it. extendBody lets the
/// page show around the pill; Scaffold then reports the nav's height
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

/// Floating glass bottom navigation (DESIGN.md 11.2 and 19), in the style of
/// the iPhone's glass tab bar: frosted pill, a light "lens" that slides to
/// the chosen tab and swells while pressed, and you can also drag a finger
/// across the pill to scrub between tabs. Icons only; each still has a
/// screen-reader label and a long-press tooltip.
class PillNav extends StatefulWidget {
  final int index;
  final ValueChanged<int> onSelect;
  const PillNav({super.key, required this.index, required this.onSelect});

  static const _items = [
    (AppIcons.home, 'Home'),
    (AppIcons.journey, 'Journey'),
    (AppIcons.profile, 'Profile'),
  ];

  static const pillKey = Key('pillNav'); // the pill itself (tests measure it)

  @override
  State<PillNav> createState() => _PillNavState();
}

class _PillNavState extends State<PillNav> {
  /// Finger position in tab units (0 = first tab centre .. 2 = last) while
  /// scrubbing; null otherwise, so the lens rests on the selected tab.
  double? _drag;
  bool _pressed = false;

  /// Which tab is under x, for a pill that is [w] wide.
  int _tabAt(double x, double w) =>
      (x / (w / PillNav._items.length)).floor().clamp(0, 2);

  void _pick(int i) {
    if (i != widget.index) AppHaptics.select(); // one tick per real change
    widget.onSelect(i);
  }

  @override
  Widget build(BuildContext context) {
    final animate = animationsOn(context);
    // All three tabs are night pages (DESIGN.md 13-14). On Home the pill sits
    // on the desk (inkRaised), so it is ink; on Journey and Profile the page
    // is ink, so the pill is the raised ink. Star / muted icons either way.
    final onDesk = widget.index == 0;
    final page = onDesk ? AppColors.inkRaised : AppColors.ink;
    final pillColor = onDesk ? AppColors.ink : AppColors.inkRaised;
    final shown = (_drag ?? widget.index.toDouble()).round();
    return DecoratedBox(
      // Page-coloured fade behind the pill: content scrolling under it
      // dissolves towards the page. It stays partly see-through (70%), so the
      // glass pill has something to blur (DESIGN.md 19).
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
          padding: const EdgeInsets.fromLTRB(32, 4, 32, 12),
          // A soft shadow lifts the pill off the page; it sits outside the
          // clip so the glass itself stays crisp.
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              boxShadow: [
                BoxShadow(
                  color: AppColors.ink.withValues(alpha: 0.45),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            // Frosted glass: what is behind the pill is blurred AND a little
            // more saturated (glass makes colours richer). The one
            // BackdropFilter in the app, kept small for slower phones.
            child: ClipRRect(
              key: PillNav.pillKey,
              borderRadius: BorderRadius.circular(999),
              child: BackdropFilter(
                filter: ImageFilter.compose(
                  outer: const ColorFilter.matrix(_saturate),
                  inner: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                ),
                child: CustomPaint(
                  foregroundPainter: const _EdgePainter(0.55),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      // Tinted glass (60%), a touch lighter at the top.
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color.alphaBlend(
                              AppColors.star.withValues(alpha: 0.08),
                              pillColor.withValues(alpha: 0.6)),
                          pillColor.withValues(alpha: 0.6),
                        ],
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: LayoutBuilder(
                        builder: (context, box) {
                          final w = box.maxWidth;
                          return GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTapDown: (_) => setState(() => _pressed = true),
                            onTapCancel: () => setState(() => _pressed = false),
                            onTapUp: (d) {
                              setState(() => _pressed = false);
                              _pick(_tabAt(d.localPosition.dx, w));
                            },
                            // Scrubbing: the lens follows the finger and the
                            // tab changes as it crosses into the next cell.
                            onHorizontalDragStart: (_) =>
                                setState(() => _pressed = true),
                            onHorizontalDragUpdate: (d) {
                              final t = (d.localPosition.dx /
                                          (w / PillNav._items.length) -
                                      0.5)
                                  .clamp(0.0, 2.0);
                              setState(() => _drag = t);
                              final i = t.round();
                              if (i != widget.index) _pick(i);
                            },
                            onHorizontalDragEnd: (_) => setState(() {
                              _drag = null;
                              _pressed = false;
                            }),
                            onHorizontalDragCancel: () => setState(() {
                              _drag = null;
                              _pressed = false;
                            }),
                            child: SizedBox(
                              height: 48, // 48 dp touch target
                              child: Stack(children: [
                                // The lens. While the finger drags it follows
                                // at once (no animation); otherwise it glides.
                                AnimatedAlign(
                                  duration: animate && _drag == null
                                      ? const Duration(milliseconds: 320)
                                      : Duration.zero,
                                  curve: Curves.easeOutCubic,
                                  alignment:
                                      Alignment((_drag ?? widget.index.toDouble()) - 1, 0),
                                  child: FractionallySizedBox(
                                    widthFactor: 1 / PillNav._items.length,
                                    heightFactor: 1,
                                    child: AnimatedScale(
                                      // Swells a little while pressed, like a
                                      // drop of glass being touched.
                                      scale: _pressed ? 1.12 : 1,
                                      duration: animate
                                          ? const Duration(milliseconds: 160)
                                          : Duration.zero,
                                      curve: Curves.easeOut,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 4),
                                        child: CustomPaint(
                                          foregroundPainter:
                                              const _EdgePainter(0.8),
                                          child: DecoratedBox(
                                            decoration: BoxDecoration(
                                              // the soft lamp tint: star icons
                                              // stay readable on it (as before)
                                              color: AppColors.lampSoft,
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Row(children: [
                                  for (final (i, (icon, label))
                                      in PillNav._items.indexed)
                                    Expanded(
                                      child: Semantics(
                                        button: true,
                                        selected: i == widget.index,
                                        label: '$label tab',
                                        onTap: () => _pick(i), // screen reader
                                        excludeSemantics: true,
                                        child: Tooltip(
                                          message: label,
                                          // the label above says it once
                                          excludeFromSemantics: true,
                                          child: Center(
                                            child: PhosphorIcon(
                                              icon,
                                              color: i == shown
                                                  ? AppColors.star
                                                  : AppColors.mutedOnDark,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ]),
                              ]),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A thin light edge that is brightest at the top-left and bottom-right and
/// fades in between, like light catching the rim of glass.
class _EdgePainter extends CustomPainter {
  final double strength; // 0..1 brightness of the brightest part
  const _EdgePainter(this.strength);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(0.5), Radius.circular(size.height)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.star.withValues(alpha: strength),
            AppColors.star.withValues(alpha: 0.04),
            AppColors.star.withValues(alpha: 0.04),
            AppColors.star.withValues(alpha: strength * 0.4),
          ],
          stops: const [0, 0.4, 0.6, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_EdgePainter old) => old.strength != strength;
}

/// Colour matrix: saturation x1.5 (the glass richens what is behind it).
const _saturate = <double>[
  1.3935, -0.3575, -0.036, 0, 0, //
  -0.1065, 1.1425, -0.036, 0, 0, //
  -0.1065, -0.3575, 1.464, 0, 0, //
  0, 0, 0, 1, 0, //
];

/// How opaque the page fade behind the glass pill gets at the bottom.
const glassFade = 0.7;
