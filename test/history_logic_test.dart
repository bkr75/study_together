import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/services/history_logic.dart';

void main() {
  test('H1: partner state ended -> save', () {
    expect(shouldSaveEndedEarly('active', 'ended'), isTrue);
  });

  test('H2: session status ended -> save', () {
    expect(shouldSaveEndedEarly('ended', 'studying'), isTrue);
  });

  test('H3: completed session -> never save as ended early', () {
    expect(shouldSaveEndedEarly('completed', 'ended'), isFalse);
    expect(shouldSaveEndedEarly('completed', 'studying'), isFalse);
  });

  test('H4: active and partner still there -> no save', () {
    expect(shouldSaveEndedEarly('active', 'studying'), isFalse);
    expect(shouldSaveEndedEarly('active', 'break'), isFalse);
    expect(shouldSaveEndedEarly('active', null), isFalse);
  });
}
