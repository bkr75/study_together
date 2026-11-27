import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/screens/main_tabs.dart';
import 'package:study_together/theme/app_theme.dart';

void main() {
  testWidgets('N1: pill nav has 3 labelled tabs, fits 320 px, tap selects', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var selected = 0;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => MaterialApp(
          theme: appTheme(),
          home: Scaffold(
            bottomNavigationBar: PillNav(
              index: selected,
              onSelect: (i) => setState(() => selected = i),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    for (final l in ['Home tab', 'Journey tab', 'Profile tab']) {
      expect(find.bySemanticsLabel(l), findsOneWidget);
    }
    await tester.tap(find.bySemanticsLabel('Journey tab'));
    await tester.pumpAndSettle();
    expect(selected, 1);
    expect(find.byTooltip('Journey'), findsOneWidget);
  });

  // Home: the pill sits on the desk; Journey and Profile: on the ink page.
  for (final (index, page) in [
    (0, AppColors.inkRaised),
    (1, AppColors.ink),
  ]) {
    testWidgets('N2: a page-coloured fade spans the full width behind the '
        'pill (tab $index)', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: appTheme(),
          home: Scaffold(
            extendBody: true,
            bottomNavigationBar: PillNav(index: index, onSelect: (_) {}),
          ),
        ),
      );
      final fade = find
          .descendant(
            of: find.byType(PillNav),
            matching: find.byWidgetPredicate(
              (w) =>
                  w is DecoratedBox &&
                  (w.decoration as BoxDecoration).gradient != null,
            ),
          )
          .first;
      final box = tester.widget<DecoratedBox>(fade).decoration as BoxDecoration;
      expect(
        (box.gradient! as LinearGradient).colors.last,
        page.withValues(alpha: glassFade),
      );
      final fadeRect = tester.getRect(fade);
      final pill = tester.getRect(find.byKey(PillNav.pillKey));
      expect(fadeRect.width, 360); // covers the sides of the pill
      expect(fadeRect.top, lessThanOrEqualTo(pill.top));
      expect(fadeRect.bottom, greaterThanOrEqualTo(pill.bottom));
    });
  }
}
