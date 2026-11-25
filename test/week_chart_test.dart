import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/screens/history_screen.dart';

void main() {
  testWidgets('H12: 7-day chart fits a 320 px wide phone without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: WeekChart(const [0, 25, 100, 0, 200, 50, 400],
              today: DateTime(2026, 12, 2)), // a Wednesday
        ),
      ),
    ));
    expect(tester.takeException(), isNull); // no RenderFlex overflow
    // Last bar is today (W), first is six days earlier (Thursday).
    final letters = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data)
        .where((s) => s != null && s.length == 1)
        .toList();
    expect(letters, ['T', 'F', 'S', 'S', 'M', 'T', 'W']);
  });
}
