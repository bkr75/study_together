import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/services/motion_settings.dart';
import 'package:study_together/theme/app_theme.dart';
import 'package:study_together/widgets/desk_scene.dart';

// "Room light" desk scene (DESIGN.md 12).

Widget scene(GlobalKey<DeskSceneState> key, Size size) => MaterialApp(
  theme: inkTheme(),
  home: Scaffold(
    body: Center(
      child: SizedBox.fromSize(
        size: size,
        child: DeskScene(
          key: key,
          partnerFaint: true,
          caption: const Text('25 min focus'),
        ),
      ),
    ),
  ),
);

void main() {
  tearDown(() => reduceMotion.value = false);

  group('Switch-on curve (pure)', () {
    test('R1: chain goes down and back up in the first 30%', () {
      expect(switchPull(0), 0);
      expect(switchPull(0.15), closeTo(1, 1e-9));
      expect(switchPull(0.3), 0);
      expect(switchPull(1), 0);
    });

    test('R2: lamp is dark while the chain is pulled, full at the end', () {
      expect(switchLevel(0), 0);
      expect(switchLevel(0.25), 0);
      expect(switchLevel(1), 1);
      expect(switchLevel(2), 1);
    });

    test('R3: one short flicker, then brighter than before it', () {
      final before = switchLevel(0.33);
      final during = switchLevel(0.38);
      final after = switchLevel(0.45);
      expect(during, lessThan(before));
      expect(after, greaterThan(before));
    });
  });

  group('Desk geometry (pure)', () {
    for (final s in const [Size(272, 112), Size(312, 300), Size(364, 520)]) {
      test(
        'R4: lamps fit inside a ${s.width.toInt()} x ${s.height.toInt()} scene',
        () {
          final g = DeskGeometry.of(s, hasCaption: true);
          expect(g.mySize, greaterThan(0));
          expect(g.mySize, lessThanOrEqualTo(180));
          // Top of my lamp is below the caption; bases are on the desk.
          expect(g.myBaseY - g.mySize * 1.10, greaterThanOrEqualTo(34 - 1e-9));
          expect(g.myBaseY, lessThanOrEqualTo(s.height));
          expect(g.partnerBaseY, greaterThanOrEqualTo(g.deskTop));
          // Both lamps stay inside the scene sideways.
          expect(g.myX - g.mySize / 2, greaterThanOrEqualTo(0));
          expect(g.partnerX + g.partnerSize / 2, lessThanOrEqualTo(s.width));
          // The partner lamp is further back: smaller.
          expect(g.partnerSize, lessThan(g.mySize));
        },
      );
    }
  });

  testWidgets('R5: switchOn lights my lamp; reduce motion = instantly, no '
      'animation left running', (tester) async {
    reduceMotion.value = true;
    final key = GlobalKey<DeskSceneState>();
    await tester.pumpWidget(scene(key, const Size(300, 240)));
    expect(find.bySemanticsLabel('Your lamp, out'), findsOneWidget);
    await key.currentState!.switchOn();
    await tester.pump();
    expect(find.bySemanticsLabel('Your lamp, lit'), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
    key.currentState!.reset();
    await tester.pump();
    expect(find.bySemanticsLabel('Your lamp, out'), findsOneWidget);
  });

  testWidgets('R6: with motion on the switch finishes and settles '
      '(nothing loops)', (tester) async {
    final key = GlobalKey<DeskSceneState>();
    await tester.pumpWidget(scene(key, const Size(300, 112)));
    final done = key.currentState!.switchOn();
    await tester.pumpAndSettle();
    await done;
    expect(find.bySemanticsLabel('Your lamp, lit'), findsOneWidget);
    expect(tester.takeException(), isNull); // no overflow at the 112 minimum
  });
}
