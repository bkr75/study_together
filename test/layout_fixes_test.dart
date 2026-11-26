import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:study_together/screens/home_screen.dart';
import 'package:study_together/screens/main_tabs.dart';
import 'package:study_together/theme/app_theme.dart';
import 'package:study_together/widgets/lamp.dart';
import 'package:study_together/widgets/ui.dart';

// Phase 8.5 layout fixes, checked at the phone widths and text scales from
// the device screenshots. The test font is wider than Fraunces/DM Sans, so a
// layout that fits here has room to spare on the phone.
const widths = [320.0, 360.0, 412.0];
const scales = [1.0, 1.3];

Future<void> pumpAt(WidgetTester tester, double width, double scale,
    Widget child) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: appTheme(),
    home: MediaQuery.withClampedTextScaling(
      minScaleFactor: scale,
      maxScaleFactor: scale,
      child: child,
    ),
  ));
}

void main() {
  testWidgets('P7: avatar shows the initial, or a lamp without a nickname',
      (tester) async {
    await pumpAt(tester, 360, 1.0,
        const Scaffold(body: Avatar(name: 'sam')));
    expect(find.text('S'), findsOneWidget);
    await pumpAt(tester, 360, 1.0, const Scaffold(body: Avatar(name: '  ')));
    expect(find.byType(Text), findsNothing);
    final icon = tester.widget<PhosphorIcon>(find.byType(PhosphorIcon));
    expect(icon.icon, PhosphorIconsDuotone.lamp);
  });

  for (final w in widths) {
    for (final s in scales) {
      testWidgets("P8: Partner's streak only from 1 day "
          '(${w.toInt()} px, x$s)', (tester) async {
        Widget at(int? n) => Theme(
            data: inkTheme(),
            child: Scaffold(
                body: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Center(child: PartnerStreak(n)))));
        for (final n in [null, 0]) {
          await pumpAt(tester, w, s, at(n));
          expect(find.byType(StreakChip), findsNothing, reason: 'streak $n');
        }
        await pumpAt(tester, w, s, at(1));
        expect(find.text("Partner's streak: 1 day"), findsOneWidget);
        await pumpAt(tester, w, s, at(365));
        expect(tester.takeException(), isNull);
        expect(find.text("Partner's streak: 365 days"), findsOneWidget);
        final chip = tester.getRect(find.byType(StreakChip));
        expect(chip.left, greaterThanOrEqualTo(24 - 0.01));
        expect(chip.right, lessThanOrEqualTo(w - 24 + 0.01));
      });

      testWidgets('P1: Home header, no overflow, chip only with streak '
          '(${w.toInt()} px, x$s)', (tester) async {
        await pumpAt(
            tester,
            w,
            s,
            const Scaffold(
                body: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    child: HomeHeader(greeting: 'Good afternoon', streak: 12))));
        expect(tester.takeException(), isNull);
        expect(find.text('12 day streak'), findsOneWidget);
        // Greeting and chip never overlap.
        final greet = tester.getRect(find.text('Good afternoon'));
        final chip = tester.getRect(find.byType(StreakChip));
        expect(greet.right, lessThanOrEqualTo(chip.left));
        expect(chip.right, lessThanOrEqualTo(w - 24 + 0.01));

        await pumpAt(
            tester,
            w,
            s,
            const Scaffold(
                body: HomeHeader(greeting: 'Good afternoon', streak: 0)));
        expect(tester.takeException(), isNull);
        expect(find.byType(StreakChip), findsNothing);
        expect(find.textContaining('streak'), findsNothing);
      });

      testWidgets('P2: last item of a tab ends 16 px above the floating nav '
          '(${w.toInt()} px, x$s)', (tester) async {
        // A phone with a 24 px gesture bar at the bottom.
        tester.view.padding = const FakeViewPadding(bottom: 24);
        await pumpAt(
          tester,
          w,
          s,
          TabsFrame(
            index: 0,
            onSelect: (_) {},
            // Same shape as the real tabs: own Scaffold, SafeArea(bottom:
            // false), list padded with tabBottomInset.
            child: Scaffold(
              body: SafeArea(
                bottom: false,
                child: Builder(
                  builder: (context) => ListView(
                    padding: EdgeInsets.fromLTRB(
                        24, 8, 24, tabBottomInset(context)),
                    children: [
                      const SizedBox(height: 1500),
                      FilledButton(
                          key: const Key('last'),
                          onPressed: () {},
                          child: const Text('Light your lamp')),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.drag(find.byType(ListView), const Offset(0, -3000));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final last = tester.getRect(find.byKey(const Key('last')));
        final pill = tester.getRect(find
            .descendant(
                of: find.byType(PillNav), matching: find.byType(DecoratedBox))
            .first);
        expect(last.bottom + 16, lessThanOrEqualTo(pill.top + 0.01));
        // ...and the pill itself sits above the 24 px gesture bar.
        expect(pill.bottom, lessThanOrEqualTo(800 - 24));
      });

      testWidgets('P5: "You" and partner have the same chip, aligned '
          '(${w.toInt()} px, x$s)', (tester) async {
        LampSide side(String label, bool mine, String state) => LampSide(
              lamp: LampWidget(
                  state: state,
                  isMine: mine,
                  label: label,
                  twoLineLabel: true),
              chipState: state,
            );
        await pumpAt(
          tester,
          w,
          s,
          Theme(
            data: inkTheme(),
            child: Scaffold(
              body: Padding(
                // Same insets and order as the Session screen's lamp row.
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  side('You', true, 'studying'),
                  const Expanded(child: SizedBox(height: 10)),
                  side('Anonymous student', false, 'studying'),
                ]),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        final chips = find.byType(StatusChip);
        expect(chips, findsNWidgets(2));
        final a = tester.getRect(chips.at(0)), b = tester.getRect(chips.at(1));
        expect(a.top, closeTo(b.top, 0.01));
        expect(a.height, closeTo(b.height, 0.01));
        expect(find.text('Studying'), findsNWidgets(2));
      });
    }
  }
}
