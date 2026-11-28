import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import '../services/motion_settings.dart';
import '../theme/app_theme.dart';
import '../widgets/brand.dart';

/// The opening moment (DESIGN.md 22). The system launch screen shows two
/// lamps on ink: the partner's already lit, mine out. This first Flutter
/// screen draws the SAME picture in the same place, so the hand-over is
/// invisible; then my chain is pulled, my lamp lights, and the name appears.
/// After about 2 s it fades into [next]. A tap skips it. With reduced motion
/// both lamps are simply lit and it moves on after a short pause.
class IntroScreen extends StatefulWidget {
  final Widget next;
  const IntroScreen({super.key, required this.next});

  /// Total length of the animation.
  static const length = Duration(milliseconds: 2200);

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: IntroScreen.length,
  );
  bool _gone = false;

  // Parts of the timeline (fractions of [IntroScreen.length]).
  late final _pullDown = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.10, 0.26, curve: Curves.easeIn),
  );
  late final _pullUp = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.26, 0.40, curve: Curves.easeOutBack),
  );
  late final _light = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.24, 0.42, curve: Curves.easeOut),
  );
  late final _name = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.42, 0.62, curve: Curves.easeOut),
  );
  late final _line = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.52, 0.72, curve: Curves.easeOut),
  );

  @override
  void initState() {
    super.initState();
    // After the first frame, so animationsOn can read the MediaQuery.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (animationsOn(context)) {
        _c.forward().whenComplete(_go);
      } else {
        _c.value = 1;
        Future.delayed(const Duration(milliseconds: 900), _go);
      }
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _go() {
    if (_gone || !mounted) return;
    _gone = true;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (_, _, _) => widget.next,
        transitionsBuilder: (_, a, _, child) =>
            FadeTransition(opacity: a, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // The system centres its launch image on the WHOLE screen, but on
    // Android this view ends above the navigation bar. Move the lamps down
    // by half that bar so the hand-over does not jump (0 on iOS).
    final view = View.of(context);
    final screenH = view.display.size.height / view.display.devicePixelRatio;
    final dy = ((screenH - MediaQuery.sizeOf(context).height) / 2).clamp(
      0.0,
      40.0,
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Ink system bars, like the launch screen (no black strip at the
      // bottom, no dark band at the top). They stay ink in the app.
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: AppColors.ink.withValues(alpha: 0),
        systemNavigationBarColor: AppColors.ink,
      ),
      child: Semantics(
        label: 'Study Together',
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _go, // skip
          child: Material(
            color: AppColors.ink, // same as the launch screen
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) => Stack(
                children: [
                  // Exactly centred, exactly launchLampsSize: matches the
                  // system launch image.
                  Center(
                    child: Transform.translate(
                      offset: Offset(0, dy),
                      child: CustomPaint(
                        size: const Size.square(launchLampsSize),
                        painter: LampPairPainter(
                          mine: _light.value,
                          pull: _pullDown.value * (1 - _pullUp.value),
                        ),
                      ),
                    ),
                  ),
                  Align(
                    alignment: const Alignment(0, 0.34),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _rise(
                          _name.value,
                          Text(
                            'Study Together',
                            style: AppText.h1.copyWith(color: AppColors.star),
                          ),
                        ),
                        const SizedBox(height: 8),
                        _rise(
                          _line.value,
                          Text(
                            'Study alone, together.',
                            style: AppText.body.copyWith(
                              color: AppColors.mutedOnDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Fades in while rising 12 px.
  Widget _rise(double t, Widget child) => Opacity(
    opacity: t,
    child: Transform.translate(offset: Offset(0, 12 * (1 - t)), child: child),
  );
}
