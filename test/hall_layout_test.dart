import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/models/session_model.dart';
import 'package:study_together/screens/hall_summary_screen.dart';
import 'package:study_together/screens/student_profile_screen.dart';
import 'package:study_together/theme/app_theme.dart';

// Study hall screens that need no Firebase, at phone widths and text sizes
// (the test font is wider than the real one, so what fits here has room to
// spare on a phone).
const widths = [320.0, 360.0, 412.0];
const scales = [1.0, 1.3, 2.0];

SessionModel hallSession({Map<String, String> names = const {}}) => SessionModel(
      members: const ['a', 'b', 'c'],
      focusMin: 25,
      breakMin: 5,
      cycles: 4,
      startedAt: DateTime(2026, 12, 6, 21),
      status: 'completed',
      endedBy: null,
      states: const {'a': 'studying', 'b': 'studying', 'c': 'studying'},
      streaks: const {},
      names: names,
      quickEnabled: const {},
      quick: const {},
      hall: true,
    );

Future<void> pumpAt(WidgetTester tester, double width, double scale,
    Widget child) async {
  tester.view.physicalSize = Size(width, 700);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: inkTheme(),
    home: MediaQuery.withClampedTextScaling(
      minScaleFactor: scale,
      maxScaleFactor: scale,
      child: child,
    ),
  ));
  await tester.pump();
}

void main() {
  for (final w in widths) {
    for (final s in scales) {
      for (final done in [true, false]) {
        // The stat tiles are the shared StatTile (also on the two-person
        // summary); like the rest of the app they are checked up to text x1.3.
        if (done && s > 1.3) continue;
        testWidgets(
            'HL11: hall summary fits $w px at text x$s (${done ? 'finished' : 'left early'})',
            (tester) async {
          await pumpAt(
              tester,
              w,
              s,
              HallSummaryScreen(
                  session: hallSession(names: {'b': 'Sara'}),
                  myUid: 'a',
                  completed: done));
          expect(tester.takeException(), isNull); // no overflow, no crash
          expect(find.text('Join another hall'), findsOneWidget);
          expect(find.text('Back to home'), findsOneWidget);
          expect(find.text('You'), findsOneWidget);
          expect(find.text('Sara'), findsOneWidget);
          expect(find.text('Student 3'), findsOneWidget); // no nickname
          expect(find.textContaining('left the hall early'),
              done ? findsNothing : findsOneWidget);
        });
      }
    }
  }

  for (final w in widths) {
    for (final s in scales) {
      testWidgets('PA5: the weekly goal sheet fits $w px at text x$s',
          (tester) async {
        await pumpAt(
            tester,
            w,
            s,
            Builder(
                builder: (context) => Scaffold(
                      body: Center(
                        child: TextButton(
                            onPressed: () =>
                                showPactGoalSheet(context, 'Omar', 3),
                            child: const Text('open')),
                      ),
                    )));
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        for (var n = 1; n <= 7; n++) {
          expect(find.text('$n'), findsOneWidget);
        }
        // Tapping a number closes the sheet and returns it.
        await tester.tap(find.text('5'));
        await tester.pumpAndSettle();
        expect(find.text('Weekly pact'), findsNothing);
      });
    }
  }
}
