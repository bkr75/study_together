import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/screens/main_tabs.dart';
import 'package:study_together/theme/app_theme.dart';

void main() {
  testWidgets('N1: pill nav has 3 labelled tabs, fits 320 px, tap selects',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var selected = 0;
    await tester.pumpWidget(StatefulBuilder(
      builder: (context, setState) => MaterialApp(
        theme: appTheme(),
        home: Scaffold(
          bottomNavigationBar: PillNav(
              index: selected, onSelect: (i) => setState(() => selected = i)),
        ),
      ),
    ));
    expect(tester.takeException(), isNull);
    for (final l in ['Home tab', 'Journey tab', 'Profile tab']) {
      expect(find.bySemanticsLabel(l), findsOneWidget);
    }
    await tester.tap(find.bySemanticsLabel('Journey tab'));
    await tester.pumpAndSettle();
    expect(selected, 1);
    expect(find.byTooltip('Journey'), findsOneWidget);
  });
}
