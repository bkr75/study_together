import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/screens/intro_screen.dart';
import 'package:study_together/theme/app_theme.dart';

const _next = Text('NEXT SCREEN');

Future<void> _pump(WidgetTester tester, {bool reduced = false}) async {
  await tester.pumpWidget(MediaQuery(
    data: MediaQueryData(disableAnimations: reduced),
    child: MaterialApp(
      theme: inkTheme(),
      home: const IntroScreen(next: _next),
    ),
  ));
}

void main() {
  testWidgets('I1: the intro plays, then fades into the next screen',
      (tester) async {
    await _pump(tester);
    expect(find.text('NEXT SCREEN'), findsNothing);
    expect(find.bySemanticsLabel('Study Together'), findsOneWidget);
    await tester.pump(IntroScreen.length ~/ 2); // halfway: still the intro
    expect(find.text('NEXT SCREEN'), findsNothing);
    await tester.pump(IntroScreen.length);
    await tester.pumpAndSettle();
    expect(find.text('NEXT SCREEN'), findsOneWidget);
    expect(find.byType(IntroScreen), findsNothing); // replaced, not stacked
    expect(tester.takeException(), isNull);
  });

  testWidgets('I2: a tap skips the intro at once', (tester) async {
    await _pump(tester);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byType(IntroScreen));
    await tester.pumpAndSettle();
    expect(find.text('NEXT SCREEN'), findsOneWidget);
  });

  testWidgets('I3: with motion off it does not animate and moves on after '
      'a short pause', (tester) async {
    await _pump(tester, reduced: true);
    await tester.pump(); // first frame + post-frame callback
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('NEXT SCREEN'), findsNothing);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(find.text('NEXT SCREEN'), findsOneWidget);
  });
}
