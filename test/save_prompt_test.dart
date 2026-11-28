import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study_together/services/save_prompt.dart';

void main() {
  group('shouldShowSaveBanner', () {
    test('S1: guest + completed + never shown -> show', () {
      expect(
          shouldShowSaveBanner(guest: true, completed: true, alreadyShown: false),
          isTrue);
    });
    test('S2: ended early -> never', () {
      expect(
          shouldShowSaveBanner(
              guest: true, completed: false, alreadyShown: false),
          isFalse);
    });
    test('S3: account user -> never', () {
      expect(
          shouldShowSaveBanner(
              guest: false, completed: true, alreadyShown: false),
          isFalse);
    });
    test('S4: already shown on this install -> never', () {
      expect(
          shouldShowSaveBanner(guest: true, completed: true, alreadyShown: true),
          isFalse);
    });
  });

  test('S5: takeSaveBanner is true once, then false (flag stored)', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await takeSaveBanner(guest: true, completed: true), isTrue);
    expect(await takeSaveBanner(guest: true, completed: true), isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('saveBannerShown'), isTrue);
  });

  test('S6: an ended-early session does not use up the one showing',
      () async {
    SharedPreferences.setMockInitialValues({});
    expect(await takeSaveBanner(guest: true, completed: false), isFalse);
    expect(await takeSaveBanner(guest: true, completed: true), isTrue);
  });
}
