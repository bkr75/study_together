import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/models/history_entry.dart';
import 'package:study_together/screens/home_screen.dart';
import 'package:study_together/screens/main_tabs.dart';
import 'package:study_together/theme/app_theme.dart';

// Step 9.0 (a): the real Home tab inside the real tab frame (floating nav),
// with the app's bundled fonts loaded so line heights match the phone.
// A fake history stream replaces Firebase.

Future<void> loadAppFonts() async {
  const files = {
    'Fraunces': ['Light', 'Regular', 'SemiBold'],
    'DMSans': ['Regular', 'Medium', 'Bold'],
  };
  for (final MapEntry(key: family, value: styles) in files.entries) {
    final loader = FontLoader(family);
    for (final s in styles) {
      loader.addFont(rootBundle.load('assets/fonts/$family-$s.ttf'));
    }
    await loader.load();
  }
}

// Worst case for space: a streak chip and a "Last session" row.
final _oneSession = [
  HistoryEntry(
      sessionId: 's1',
      startedAt: DateTime.now(),
      focusMin: 25,
      breakMin: 5,
      cycles: 4,
      completed: true),
];

Future<void> pumpHome(WidgetTester tester, double width, double scale) async {
  // 640 dp tall phone with a 24 dp status bar.
  tester.view.physicalSize = Size(width, 640);
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(top: 24);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: appTheme(),
    home: MediaQuery.withClampedTextScaling(
      minScaleFactor: scale,
      maxScaleFactor: scale,
      child: TabsFrame(
        index: 0,
        onSelect: (_) {},
        child: HomeScreen(
            onOpenJourney: () {},
            history: Stream.value(_oneSession),
            // Worst case for the wall note: two lines, many lamps.
            lit: Stream.value({
              for (var i = 0; i < 15; i++)
                'u$i': DateTime.now().millisecondsSinceEpoch,
            })),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

/// The hero card: the box that gives it its 112 px minimum.
final heroBox = find.byWidgetPredicate(
    (w) => w is ConstrainedBox && w.constraints.minHeight == 112);

/// The vertical FillScroll of Home (the chip row scrolls sideways).
ScrollPosition homeScroll(WidgetTester tester) => tester
    .stateList<ScrollableState>(find.byType(Scrollable))
    .firstWhere((s) => s.position.axis == Axis.vertical)
    .position;

void main() {
  setUpAll(loadAppFonts);

  for (final w in [320.0, 360.0, 412.0]) {
    for (final s in [1.0, 1.3]) {
      testWidgets('H1: Home at ${w.toInt()} x 640, text x$s', (tester) async {
        await pumpHome(tester, w, s);
        expect(tester.takeException(), isNull); // no overflow

        // Everything in its place, the "This week" strip is gone.
        expect(find.text('THIS WEEK'), findsNothing);
        expect(find.byKey(const Key('intentSlot')), findsOneWidget);
        expect(find.text('LAST SESSION'), findsOneWidget);

        // CTA fully above the floating pill.
        final cta = tester.getRect(find.widgetWithText(FilledButton, 'Light your lamp'));
        final pill = tester.getRect(find.byKey(PillNav.pillKey));
        expect(cta.bottom, lessThanOrEqualTo(pill.top));

        // The chips are ONE row that scrolls sideways; Custom is last.
        final first = tester.getRect(find.text('25/5'));
        final custom = tester.getRect(find.text('Custom'));
        expect(custom.top, closeTo(first.top, 0.5));
        expect(custom.left, greaterThan(first.left));
        expect(
            find.ancestor(
                of: find.text('Custom'),
                matching: find.byWidgetPredicate((wd) =>
                    wd is SingleChildScrollView &&
                    wd.scrollDirection == Axis.horizontal)),
            findsOneWidget);

        final pos = homeScroll(tester);
        expect(tester.getSize(heroBox).height, greaterThanOrEqualTo(112));
        if (s == 1.0) {
          // Fits one screen: nothing to scroll.
          expect(pos.maxScrollExtent, 0, reason: 'Home scrolls at 1.0');
        } else {
          // Large text: may scroll; the end must be reachable above the CTA.
          pos.jumpTo(pos.maxScrollExtent);
          await tester.pump();
          final last = tester.getRect(find.text('LAST SESSION'));
          expect(last.bottom, lessThan(cta.top));
        }
      });
    }
  }
}
