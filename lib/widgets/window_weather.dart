import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show Ticker;
import '../services/motion_settings.dart';
import '../services/weather_logic.dart';
import '../theme/app_theme.dart';

/// The weather in the room's window (DESIGN.md 24), drawn over the window's
/// night sky. Positions come from the shared server time ([serverOffset] is
/// this phone's offset from it), so both partners see the same raindrops
/// and the same shooting star at the same moment. With reduced motion the
/// rain or snow is still and there are no shooting stars.
class WindowWeather extends StatefulWidget {
  final Sky sky;
  final Duration serverOffset;
  const WindowWeather({
    super.key,
    required this.sky,
    this.serverOffset = Duration.zero,
  });

  @override
  State<WindowWeather> createState() => _WindowWeatherState();
}

class _WindowWeatherState extends State<WindowWeather>
    with SingleTickerProviderStateMixin {
  Ticker? _ticker;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A clear sky only moves when a star falls, but the ticker is what
    // notices that moment, so every sky gets one while motion is allowed.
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
    final still = _ticker == null;
    final ms = still
        ? 0 // one fixed, calm picture
        : DateTime.now().add(widget.serverOffset).millisecondsSinceEpoch;
    return CustomPaint(
      painter: _WeatherPainter(widget.sky, ms, showStar: !still),
    );
  }
}

class _WeatherPainter extends CustomPainter {
  final Sky sky;
  final int ms;
  final bool showStar;
  const _WeatherPainter(this.sky, this.ms, {required this.showStar});

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    canvas.save();
    // Inside the frame only (the frame is drawn by RoomPainter).
    canvas.clipRRect(
      RRect.fromRectAndRadius(r.deflate(1.5), const Radius.circular(5)),
    );

    if (sky == Sky.rain || sky == Sky.snow) {
      // A thin cloud veil dims the moon and stars.
      canvas.drawRect(
        r,
        Paint()..color = AppColors.inkRaised.withValues(alpha: 0.45),
      );
      final drop = Paint()
        ..color = AppColors.star.withValues(alpha: sky == Sky.rain ? 0.35 : 0.8)
        ..strokeWidth = 1
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < particleCount; i++) {
        final (fx, fy) = particleAt(sky, i, ms);
        final p = Offset(fx * size.width, fy * size.height);
        if (sky == Sky.rain) {
          final len = size.height * 0.10;
          canvas.drawLine(p, p + Offset(len * 0.25, len), drop);
        } else {
          canvas.drawCircle(p, 1.4, drop);
        }
      }
    }

    final t = showStar ? shootingStar(sky, ms) : null;
    if (t != null) {
      // From the upper left towards the lower right, fading at both ends.
      final from = Offset(size.width * 0.05, size.height * 0.15);
      final to = Offset(size.width * 0.85, size.height * 0.55);
      final head = Offset.lerp(from, to, t)!;
      final tail = Offset.lerp(from, to, (t - 0.35).clamp(0.0, 1.0))!;
      final fade = t < 0.8 ? 1.0 : (1 - t) / 0.2;
      canvas.drawLine(
        tail,
        head,
        Paint()
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..shader = LinearGradient(
            colors: [
              AppColors.star.withValues(alpha: 0),
              AppColors.star.withValues(alpha: 0.9 * fade),
            ],
          ).createShader(Rect.fromPoints(tail, head)),
      );
      canvas.drawCircle(
        head,
        1.8,
        Paint()..color = AppColors.star.withValues(alpha: fade),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_WeatherPainter old) =>
      old.ms != ms || old.sky != sky || old.showStar != showStar;
}
