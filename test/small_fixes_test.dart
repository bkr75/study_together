import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/screens/create_account_screen.dart';
import 'package:study_together/screens/privacy_screen.dart';
import 'package:study_together/services/keep_awake.dart';
import 'package:study_together/theme/app_icons.dart';
import 'package:study_together/theme/app_theme.dart';

// Fixes of 8 Dec 2026 (before the UAT): keep the screen on during a session,
// and a link to the privacy notice on Create account. (The third fix, clearing
// an old match before a search, is one Firebase call and is checked on the
// device and the emulator: docs/test_cases.md, M1.)

bool _ticked(WidgetTester tester) => find
    .byWidgetPredicate((w) => w is PhosphorIcon && w.icon == AppIcons.done)
    .evaluate()
    .isNotEmpty;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'K1: keepScreenOn ends normally, even without a phone behind it',
    () async {
      // In a test the plugin never answers; the call must still end (it gives up
      // after 2 s) and never throw, so it can never break a session.
      await keepScreenOn(true);
      await keepScreenOn(false);
    },
  );

  testWidgets('L1: tapping "privacy notice" opens the notice, box stays off', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: inkTheme(), home: const CreateAccountScreen()),
    );
    expect(_ticked(tester), isFalse);

    await tester.tapOnText(find.textRange.ofSubstring('privacy notice'));
    await tester.pumpAndSettle();

    expect(find.byType(PrivacyScreen), findsOneWidget);
    // Back to the form: the checkbox was not ticked by the link.
    Navigator.of(tester.element(find.byType(PrivacyScreen))).pop();
    await tester.pumpAndSettle();
    expect(find.byType(CreateAccountScreen), findsOneWidget);
    expect(_ticked(tester), isFalse);
  });

  testWidgets('L2: tapping the rest of the sentence still ticks the box', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: inkTheme(), home: const CreateAccountScreen()),
    );
    await tester.tapOnText(find.textRange.ofSubstring('be kind'));
    await tester.pumpAndSettle();
    expect(_ticked(tester), isTrue);
  });
}
