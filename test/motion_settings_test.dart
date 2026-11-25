import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/services/motion_settings.dart';

void main() {
  group('motionAllowed (Reduce motion)', () {
    test('M1: phone allows animations, switch off -> motion on', () {
      expect(motionAllowed(systemDisabled: false, userReduced: false), isTrue);
    });
    test('M2: Reduce motion switch on -> motion off', () {
      expect(motionAllowed(systemDisabled: false, userReduced: true), isFalse);
    });
    test('M3: phone "remove animations" on, switch off -> motion off', () {
      expect(motionAllowed(systemDisabled: true, userReduced: false), isFalse);
    });
    test('M4: both off -> motion off', () {
      expect(motionAllowed(systemDisabled: true, userReduced: true), isFalse);
    });
  });
}
