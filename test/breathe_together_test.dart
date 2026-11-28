import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/theme/app_theme.dart';
import 'package:study_together/widgets/breathe_together.dart';

Future<void> _pump(
  WidgetTester tester,
  Duration intoBreak, {
  bool reduced = false,
}) async {
  tester.view.physicalSize = const Size(320, 400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(disableAnimations: reduced),
      child: MaterialApp(
        theme: inkTheme(),
        home: Scaffold(
          body: BreatheTogether(breakStart: DateTime.now().subtract(intoBreak)),
        ),
      ),
    ),
  );
}

void main() {
  // Mid-step times, so the real clock moving a little cannot flip the step.
  for (final (secs, cue) in [
    (2, 'Breathe in'),
    (6, 'Hold'),
    (10, 'Breathe out'),
  ]) {
    testWidgets('BT1: $secs s into the break the cue is "$cue"', (
      tester,
    ) async {
      await _pump(tester, Duration(seconds: secs), reduced: true);
      expect(find.textContaining(cue), findsOneWidget);
      expect(tester.takeException(), isNull); // fits 320 px
    });
  }

  testWidgets('BT2: screen readers get one calm description', (tester) async {
    await _pump(tester, const Duration(seconds: 1), reduced: true);
    expect(
      find.bySemanticsLabel(RegExp('Breathe together with your partner')),
      findsOneWidget,
    );
  });

  testWidgets('BT3: with motion on it redraws every frame and is disposed '
      'cleanly', (tester) async {
    await _pump(tester, const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 16));
    expect(find.textContaining('Breathe in'), findsOneWidget);
    await tester.pumpWidget(const SizedBox()); // ticker must stop
    expect(tester.takeException(), isNull);
  });
}
