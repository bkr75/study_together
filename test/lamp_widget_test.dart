import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/services/glow_logic.dart';
import 'package:study_together/services/motion_settings.dart';
import 'package:study_together/theme/app_theme.dart';
import 'package:study_together/widgets/lamp.dart';

/// The Session lamp row (my lamp, pool, partner lamp) on a 320 px phone.
Widget lampRow(String partnerState) => MaterialApp(
  theme: inkTheme(),
  home: Scaffold(
    body: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Breathing(
        builder: (context, breath) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 104,
              child: LampWidget(
                state: 'studying',
                isMine: true,
                label: 'You',
                breath: breath,
              ),
            ),
            Expanded(
              child: PoolOfLight(
                fraction: 0.6,
                level: 1,
                color: AppColors.lamp,
                breath: breath,
              ),
            ),
            SizedBox(
              width: 104,
              child: LampWidget(
                state: partnerState,
                isMine: false,
                label: 'Anonymous student',
                intentLabel: 'Revise',
                breath: breath,
              ),
            ),
          ],
        ),
      ),
    ),
  ),
);

void small(WidgetTester tester) {
  tester.view.physicalSize = const Size(320, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  tearDown(() => reduceMotion.value = false);

  const spoken = {
    'studying': "Anonymous student's lamp, studying",
    'break': "Anonymous student's lamp, on a break",
    'ended': "Anonymous student's lamp, out",
  };

  for (final e in spoken.entries) {
    testWidgets('L1-${e.key}: renders at 320 px with reduce motion, no '
        'overflow, Semantics label present', (tester) async {
      small(tester);
      reduceMotion.value = true;
      await tester.pumpWidget(lampRow(e.key));
      // Settles = nothing is animating: the glow is static.
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.bySemanticsLabel(e.value), findsOneWidget);
      expect(find.bySemanticsLabel('Your lamp, studying'), findsOneWidget);
    });
  }

  testWidgets('L2: breathing runs with motion on and stops in the background',
      (tester) async {
    small(tester);
    await tester.pumpWidget(lampRow('studying'));
    await tester.pump(const Duration(milliseconds: 700)); // past the fade-in
    expect(tester.hasRunningAnimations, isTrue);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('L3: phone "remove animations" setting also stops breathing',
      (tester) async {
    small(tester);
    await tester.pumpWidget(MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: lampRow('break'),
    ));
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('L4: cycle dots announce the cycle and settle with reduce motion',
      (tester) async {
    reduceMotion.value = true;
    await tester.pumpWidget(MaterialApp(
      theme: inkTheme(),
      home: Scaffold(
        body: Breathing(
          builder: (context, breath) => CycleDots(
              const [DotState.done, DotState.current, DotState.upcoming],
              breath: breath),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Cycle 2 of 3'), findsOneWidget);
  });
}
