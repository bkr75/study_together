// Draws the app icon and the launch-screen images from code, with the same
// LampPairPainter the app uses, so the icon IS the app's two lamps
// (DESIGN.md 22).
//
// Run it only when the artwork changes (it is not part of `flutter test`):
//   flutter test tool/render_brand_test.dart
// then regenerate the platform files:
//   dart run flutter_launcher_icons
//   dart run flutter_native_splash:create
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/theme/app_theme.dart';
import 'package:study_together/widgets/brand.dart';

/// The night behind the lamps: raised ink in the middle fading to the
/// window's night at the edges.
void paintNight(Canvas canvas, double size) {
  final rect = Rect.fromLTWH(0, 0, size, size);
  canvas.drawRect(
    rect,
    Paint()
      ..shader = const RadialGradient(
        center: Alignment(0, 0.15),
        radius: 0.75,
        colors: [AppColors.inkRaised, AppColors.ink, AppColors.night],
        stops: [0, 0.6, 1],
      ).createShader(rect),
  );
}

Future<void> _save(String path, double size, void Function(Canvas) draw) async {
  final rec = ui.PictureRecorder();
  draw(Canvas(rec));
  final img = await rec.endRecording().toImage(size.toInt(), size.toInt());
  final png = await img.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(png!.buffer.asUint8List());
}

/// The two lamps drawn at [k] of the canvas, centred.
void Function(Canvas) lamps(double size, double k, {double mine = 1}) => (c) {
  c.save();
  c.translate(size * (1 - k) / 2, size * (1 - k) / 2);
  LampPairPainter(mine: mine).paint(c, Size.square(size * k));
  c.restore();
};

void main() {
  test('render brand images', () async {
    await TestWidgetsFlutterBinding.ensureInitialized().runAsync(() async {
      const s = 1024.0;
      // Full icon (iOS, older Android): night + both lamps lit.
      await _save('assets/brand/icon.png', s, (c) {
        paintNight(c, s);
        lamps(s, 1)(c);
      });
      // Android adaptive icon: lamps only, inside the round mask's safe
      // circle; the background is plain ink (pubspec).
      await _save('assets/brand/icon_foreground.png', s, lamps(s, 0.66));
      // Launch screens: the partner's lamp is already lit, mine is out; the
      // in-app intro then switches mine on. Both are sized so the lamps
      // appear [launchLampsSize] dp wide, the size the intro draws them at:
      // Android < 12 and iOS show this 1024 px image at 256 dp,
      await _save(
        'assets/brand/splash.png',
        s,
        lamps(s, launchLampsSize / 256, mine: 0),
      );
      // Android 12+ shows it at 288 dp inside a circle.
      await _save(
        'assets/brand/splash_android12.png',
        s,
        lamps(s, launchLampsSize / 288, mine: 0),
      );
    });
  });
}
