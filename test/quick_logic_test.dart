import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/services/quick_logic.dart';

void main() {
  group('canSendQuick', () {
    test('Q1: both enabled, never sent -> true', () {
      expect(canSendQuick(true, true, null, 1000), true);
    });

    test('Q2: I am disabled -> false', () {
      expect(canSendQuick(false, true, null, 1000), false);
    });

    test('Q3: partner is disabled -> false', () {
      expect(canSendQuick(true, false, null, 1000), false);
    });

    test('Q4: both disabled -> false', () {
      expect(canSendQuick(false, false, null, 1000), false);
    });

    test('Q5: 9999 ms after the last send -> false', () {
      expect(canSendQuick(true, true, 0, 9999), false);
    });

    test('Q6: exactly 10000 ms after the last send -> true', () {
      expect(canSendQuick(true, true, 0, 10000), true);
    });

    test('Q7: long after the last send -> true', () {
      expect(canSendQuick(true, true, 0, 60000), true);
    });

    test('Q8: cooldown never overrides a disabled toggle', () {
      expect(canSendQuick(true, false, 0, 60000), false);
    });
  });

  group('shouldShowMessage', () {
    test('Q11: enabled, new message -> true', () {
      expect(shouldShowMessage(true, 2000, null), true);
      expect(shouldShowMessage(true, 2000, 1000), true);
    });

    test('Q12: I am disabled -> false', () {
      expect(shouldShowMessage(false, 2000, null), false);
    });

    test('Q13: same ts already shown -> false (no repeat on rebuild)', () {
      expect(shouldShowMessage(true, 2000, 2000), false);
    });

    test('Q14: older ts than the last shown -> false', () {
      expect(shouldShowMessage(true, 1000, 2000), false);
    });

    test('Q15: no message (null ts) -> false', () {
      expect(shouldShowMessage(true, null, null), false);
    });
  });
}
