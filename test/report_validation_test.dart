import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/models/report_model.dart';

void main() {
  test('R1: valid report -> null', () {
    expect(validateReport(reason: 'Spam', reporterUid: 'a', reportedUid: 'b'),
        isNull);
  });

  test('R2: empty reason is rejected', () {
    expect(validateReport(reason: '', reporterUid: 'a', reportedUid: 'b'),
        isNotNull);
  });

  test('R3: unknown reason is rejected', () {
    expect(validateReport(reason: 'Boring', reporterUid: 'a', reportedUid: 'b'),
        isNotNull);
  });

  test('R4: reporting yourself is rejected', () {
    expect(validateReport(reason: 'Spam', reporterUid: 'a', reportedUid: 'a'),
        isNotNull);
  });

  test('R5: missing partner uid is rejected', () {
    expect(validateReport(reason: 'Spam', reporterUid: 'a', reportedUid: null),
        isNotNull);
    expect(validateReport(reason: 'Spam', reporterUid: 'a', reportedUid: ''),
        isNotNull);
  });
}
