import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/services/timer_logic.dart';

Duration ms(int n) => Duration(milliseconds: n);

void main() {
  group('ignitionPhase (3-2-1)', () {
    test('I1: negative elapsed (clock skew before start) counts as 0 -> 3', () {
      expect(ignitionPhase(ms(-1500)), 3);
    });
    test('I2: zero -> 3', () => expect(ignitionPhase(Duration.zero), 3));
    test('I3: 0.999 s -> 3', () => expect(ignitionPhase(ms(999)), 3));
    test('I4: 1 s -> 2', () => expect(ignitionPhase(ms(1000)), 2));
    test('I5: 2.999 s -> 1', () => expect(ignitionPhase(ms(2999)), 1));
    test('I6: 3 s -> null (lamps lit)', () => expect(ignitionPhase(ms(3000)), isNull));
    test('I7: very large (screen opened late) -> null, skipped', () {
      expect(ignitionPhase(const Duration(days: 3)), isNull);
    });
    test('I8: does not change the timer during ignition', () {
      // Same values as T1: the timer is independent of the countdown.
      expect(currentPhase(ms(2000), 25, 5, 4), Phase.focus);
      expect(remainingInPhase(ms(2000), 25, 5, 4),
          const Duration(minutes: 24, seconds: 58));
    });
  });
}
