import 'dart:math';
import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/services/lamp_color.dart';
import 'package:study_together/theme/app_theme.dart';

// WCAG 2.x contrast ratio, computed from the real tokens in app_theme.dart.
// DESIGN.md: "re-run if a colour changes" -> this test does it automatically.
double _channel(double c) =>
    c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4).toDouble();

double _luminance(Color c) =>
    0.2126 * _channel(c.r) + 0.7152 * _channel(c.g) + 0.0722 * _channel(c.b);

double contrast(Color a, Color b) {
  final x = _luminance(a), y = _luminance(b);
  return (max(x, y) + 0.05) / (min(x, y) + 0.05);
}

void main() {
  group('Colour contrast (WCAG)', () {
    // Text pairs actually used on screens: need 4.5:1.
    final text = {
      'C1 star on ink': (AppColors.star, AppColors.ink),
      'C2 star on inkRaised': (AppColors.star, AppColors.inkRaised),
      'C3 mutedOnDark on ink': (AppColors.mutedOnDark, AppColors.ink),
      'C4 mutedOnDark on inkRaised': (
        AppColors.mutedOnDark,
        AppColors.inkRaised,
      ),
      'C5 ink on lamp (filled button on ink)': (AppColors.ink, AppColors.lamp),
      'C6 ink on paper': (AppColors.ink, AppColors.paper),
      'C7 star on ink (filled button on paper)': (
        AppColors.star,
        AppColors.ink,
      ),
      'C8 mutedOnLight on paper': (AppColors.mutedOnLight, AppColors.paper),
      'C9 successText on paper': (AppColors.successText, AppColors.paper),
      'C10 alertText on paper': (AppColors.alertText, AppColors.paper),
      'C11 white on alertText (danger button)': (
        AppColors.surface,
        AppColors.alertText,
      ),
      'C13 ink on surfaceMuted (grouped lists)': (
        AppColors.ink,
        AppColors.surfaceMuted,
      ),
      'C14 mutedOnLight on surfaceMuted': (
        AppColors.mutedOnLight,
        AppColors.surfaceMuted,
      ),
      'C15 successText on surfaceMuted': (
        AppColors.successText,
        AppColors.surfaceMuted,
      ),
      'C16 lamp thumb on ink track (toggle on)': (
        AppColors.lamp,
        AppColors.ink,
      ),
      // Night pages (DESIGN.md 14-15).
      'C17 success on inkRaised (history rows, Privacy ticks)': (
        AppColors.success,
        AppColors.inkRaised,
      ),
      'C18 alertOnDark on inkRaised (Delete in a dialog)': (
        AppColors.alertOnDark,
        AppColors.inkRaised,
      ),
      'C19 alertOnDark on ink': (AppColors.alertOnDark, AppColors.ink),
      'C20 ink on lamp (selected pill, checkbox tick)': (
        AppColors.ink,
        AppColors.lamp,
      ),
    };
    text.forEach((name, pair) {
      test('$name >= 4.5', () {
        expect(contrast(pair.$1, pair.$2), greaterThanOrEqualTo(4.5));
      });
    });

    // The "never do" pairs from DESIGN.md really fail, so they stay banned.
    test('C12 success / alert / lamp as text on paper fail 4.5', () {
      expect(contrast(AppColors.success, AppColors.paper), lessThan(4.5));
      expect(contrast(AppColors.alert, AppColors.paper), lessThan(4.5));
      expect(contrast(AppColors.lamp, AppColors.paper), lessThan(4.5));
    });
  });

  // Lamp colours the student can choose (DESIGN.md 19).
  group('Lamp hues', () {
    for (final e in lampHues.entries) {
      test('C21-${e.key.name}: ink text on the lamp (filled button) >= 7', () {
        expect(contrast(AppColors.ink, e.value), greaterThanOrEqualTo(7));
      });
      test('C22-${e.key.name}: the lamp as text on ink (3-2-1) >= 4.5', () {
        expect(contrast(e.value, AppColors.ink), greaterThanOrEqualTo(4.5));
      });
    }
  });

  test('C23: AppColors.lamp follows the chosen hue; unknown names = amber', () {
    addTearDown(() => lampHue.value = LampHue.amber);
    lampHue.value = LampHue.violet;
    expect(AppColors.lamp, lampHues[LampHue.violet]);
    expect(
      AppColors.lampSoft,
      lampHues[LampHue.violet]!.withValues(alpha: 0.22),
    );
    expect(hueFromName('rose'), LampHue.rose);
    expect(hueFromName('neon'), LampHue.amber);
    expect(hueFromName(null), LampHue.amber);
  });
}
