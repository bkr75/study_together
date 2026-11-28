import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/services/breath_logic.dart';

Duration s(num seconds) => Duration(milliseconds: (seconds * 1000).round());

void main() {
  group('breathAt', () {
    test('BR1: the break starts with an empty breath in, 4 s to go', () {
      final b = breathAt(Duration.zero);
      expect(b.step, BreathStep.inhale);
      expect(b.fullness, 0);
      expect(b.secondsLeft, 4);
    });

    test('BR2: halfway through breathing in the lungs are half full', () {
      final b = breathAt(s(2));
      expect(b.step, BreathStep.inhale);
      expect(b.fullness, closeTo(0.5, 1e-9));
      expect(b.secondsLeft, 2);
    });

    test('BR3: 4 s in: hold, full, 4 s to go', () {
      final b = breathAt(s(4));
      expect((b.step, b.fullness, b.secondsLeft), (BreathStep.hold, 1.0, 4));
    });

    test(
      'BR4: 8 s in: breathe out from full; 11 s: half; 13.5 s: 1 s left',
      () {
        expect(breathAt(s(8)).step, BreathStep.exhale);
        expect(breathAt(s(8)).fullness, 1);
        expect(breathAt(s(11)).fullness, closeTo(0.5, 1e-9));
        expect(breathAt(s(13.5)).secondsLeft, 1);
      },
    );

    test('BR5: after 14 s the next breath starts again; negative = start', () {
      expect(breathAt(s(14)).step, BreathStep.inhale);
      expect(breathAt(s(14)).fullness, 0);
      expect(breathAt(s(30)).fullness, closeTo(0.5, 1e-9)); // 30 = 28 + 2
      expect(breathAt(s(-5)).fullness, 0);
    });

    test('BR6: two phones with the same break time agree exactly', () {
      for (var ms = 0; ms < 60000; ms += 137) {
        final a = breathAt(Duration(milliseconds: ms));
        final b = breathAt(Duration(milliseconds: ms));
        expect(
          (a.step, a.fullness, a.secondsLeft),
          (b.step, b.fullness, b.secondsLeft),
        );
      }
    });
  });

  group('timeIntoBreak', () {
    // 25 / 5 x 4: the first break starts at 25:00, the second at 55:00.
    test('BR7: null during focus and after the end', () {
      expect(timeIntoBreak(s(60), 25, 5, 4), isNull);
      expect(timeIntoBreak(s(120 * 60), 25, 5, 4), isNull);
    });

    test('BR8: measured from the start of the current break', () {
      expect(timeIntoBreak(s(25 * 60), 25, 5, 4), Duration.zero);
      expect(timeIntoBreak(s(25 * 60 + 90), 25, 5, 4), s(90));
      expect(timeIntoBreak(s(55 * 60 + 10), 25, 5, 4), s(10)); // 2nd break
    });
  });
}
