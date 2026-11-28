import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/services/weather_logic.dart';
import 'package:study_together/theme/app_theme.dart';
import 'package:study_together/widgets/desk_scene.dart';
import 'package:study_together/widgets/window_weather.dart';

Future<void> _pump(WidgetTester tester, Sky? sky, {bool reduced = false}) =>
    tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: MaterialApp(
          theme: inkTheme(),
          home: Scaffold(
            body: SizedBox(
              height: 260,
              child: DeskScene(
                myState: 'studying',
                partnerState: 'studying',
                sky: sky,
              ),
            ),
          ),
        ),
      ),
    );

void main() {
  for (final sky in Sky.values) {
    testWidgets('W7: the session room draws $sky in its window', (
      tester,
    ) async {
      await _pump(tester, sky);
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(WindowWeather), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('W8: other screens (no sky) keep the plain night window', (
    tester,
  ) async {
    await _pump(tester, null);
    expect(find.byType(WindowWeather), findsNothing);
  });

  testWidgets('W9: with motion off the weather is a still picture', (
    tester,
  ) async {
    await _pump(tester, Sky.snow, reduced: true);
    await tester.pumpAndSettle(); // settles: nothing ticks
    expect(find.byType(WindowWeather), findsOneWidget);
  });
}
