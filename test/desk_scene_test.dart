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

/// Home-style scene whose lamp can be pulled; counts how often it was lit.
Widget pullable(GlobalKey<DeskSceneState> key, List<int> lit) => MaterialApp(
  theme: inkTheme(),
  home: Scaffold(
    body: Center(
      child: SizedBox(
        width: 320,
        height: 300,
        child: DeskScene(
          key: key,
          partnerFaint: true,
          onLight: () {
            lit.add(1);
            key.currentState!.switchOn();
          },
        ),
      ),
    ),
  ),
);

/// Centre of my lamp in a 320 x 300 scene centred on the test screen.
Offset myLamp(WidgetTester tester) {
  final scene = tester.getRect(find.byType(DeskScene));
  final g = DeskGeometry.of(scene.size);
  return scene.topLeft +
      Offset(g.myX, g.myBaseY - g.mySize * 0.6); // the shade/chain area
}

void main() {
  tearDown(() => reduceMotion.value = false);

  group('Pull chain (Home)', () {
    testWidgets('R9: a short pull springs back and does not light the lamp', (
      tester,
    ) async {
      final key = GlobalKey<DeskSceneState>(), lit = <int>[];
      await tester.pumpWidget(pullable(key, lit));
      // 40% of the travel: below the 60% threshold.
      await tester.drag(
        find.bySemanticsLabel('Your lamp, out'),
        Offset(0, DeskSceneState.dragTravel * 0.4),
      );
      await tester.pumpAndSettle();
      expect(lit, isEmpty);
      expect(find.bySemanticsLabel('Your lamp, out'), findsOneWidget);
    });

    testWidgets('R10: a full pull lights the lamp once', (tester) async {
      final key = GlobalKey<DeskSceneState>(), lit = <int>[];
      await tester.pumpWidget(pullable(key, lit));
      await tester.dragFrom(
        myLamp(tester),
        const Offset(0, DeskSceneState.dragTravel + 20),
      );
      await tester.pumpAndSettle();
      expect(lit, [1]);
      expect(find.bySemanticsLabel('Your lamp, lit'), findsOneWidget);
      // Lit: no longer pullable, a second pull does nothing.
      await tester.dragFrom(
        myLamp(tester),
        const Offset(0, DeskSceneState.dragTravel + 20),
      );
      await tester.pumpAndSettle();
      expect(lit, [1]);
    });

    testWidgets('R11: one-tap alternative: the lamp is a labelled button and '
        'a tap lights it (no dragging needed)', (tester) async {
      final key = GlobalKey<DeskSceneState>(), lit = <int>[];
      await tester.pumpWidget(pullable(key, lit));
      final lamp = find.bySemanticsLabel('Your lamp, out');
      expect(
        tester.getSemantics(lamp),
        isSemantics(isButton: true, hint: 'Lights your lamp'),
      );
      await tester.tap(lamp);
      await tester.pumpAndSettle();
      expect(lit, [1]);
    });
  });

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

  testWidgets('R7: with myState given, both lamps follow their status '
      '(Session: break / partner left)', (tester) async {
    reduceMotion.value = true;
    Widget at(String mine, String partner) => MaterialApp(
      theme: inkTheme(),
      home: Scaffold(
        body: SizedBox(
          width: 320,
          height: 200,
          child: DeskScene(
            myState: mine,
            partnerState: partner,
            partnerName: 'Sam',
            poolFraction: 0.5,
          ),
        ),
      ),
    );
    await tester.pumpWidget(at('studying', 'studying'));
    expect(find.bySemanticsLabel('Your lamp, studying'), findsOneWidget);
    expect(find.bySemanticsLabel("Sam's lamp, studying"), findsOneWidget);
    await tester.pumpWidget(at('break', 'ended'));
    await tester.pump();
    expect(find.bySemanticsLabel('Your lamp, on a break'), findsOneWidget);
    expect(find.bySemanticsLabel("Sam's lamp, out"), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final w in const [272.0, 364.0]) {
    testWidgets('R8: each label is centred under its own lamp '
        '(${w.toInt()} px)', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: inkTheme(),
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: w,
                child: const DeskLabels(
                  mine: DeskLabel('You', 'studying'),
                  partner: DeskLabel('Anonymous student', 'break'),
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      final you = tester.getCenter(find.text('You'));
      final them = tester.getCenter(find.text('Anonymous student'));
      expect(you.dx, closeTo(DeskGeometry.myXf * w, 0.5));
      expect(them.dx, closeTo(DeskGeometry.partnerXf * w, 0.5));
    });
  }

  test('R12: the star rises from the pool on the desk into the window', () {
    final g = DeskGeometry.of(const Size(327, 260));
    final w = g.window;
    expect(w, isNotNull, reason: 'the Summary desk is tall enough for one');
    final start = starPath(g, 0), end = starPath(g, 1);
    expect(start.dy, greaterThan(g.deskTop)); // on the desk
    expect(start.dx, closeTo((g.myX + g.partnerX) / 2, 0.01)); // between lamps
    expect(end.dx, closeTo(w!.center.dx, 0.01));
    expect(end.dy, closeTo(w.center.dy, 0.01));
    // It only ever goes up on the way.
    var last = start.dy;
    for (var i = 1; i <= 20; i++) {
      final y = starPath(g, i / 20).dy;
      expect(y, lessThanOrEqualTo(last + 1e-9));
      last = y;
    }
    // No window (short scene): it still ends inside the scene, top right.
    final small = DeskGeometry.of(const Size(300, 112));
    expect(small.window, isNull);
    final e = starPath(small, 1);
    expect(e.dx, inInclusiveRange(0, 300));
    expect(e.dy, inInclusiveRange(0, 112));
  });

  testWidgets('R13: the intent line is shown and both chips stay level when '
      'only one side chose an intent', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: inkTheme(),
        home: const Scaffold(
          body: SizedBox(
            width: 320,
            child: DeskLabels(
              mine: DeskLabel('You', 'studying', intent: 'Code'),
              partner: DeskLabel('Anonymous student', 'studying'),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Code'), findsOneWidget);
    final chips = find.text('Studying');
    expect(
      tester.getRect(chips.at(0)).top,
      closeTo(tester.getRect(chips.at(1)).top, 0.01),
    );
  });

  testWidgets('R14: the room flies between screens (Hero) and back, with no '
      'error; with motion off the screens simply change', (tester) async {
    for (final reduce in [false, true]) {
      reduceMotion.value = reduce;
      final key = GlobalKey<DeskSceneState>(); // Home's room has a key
      final nav = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: nav,
          theme: inkTheme(),
          home: Scaffold(
            body: SizedBox(
              height: 300,
              child: DeskScene(key: key, hero: true, partnerFaint: true),
            ),
          ),
        ),
      );
      nav.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(
            body: Padding(
              padding: EdgeInsets.all(24),
              child: SizedBox(
                height: 220,
                child: DeskScene(hero: true, myState: 'studying', radius: 28),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      // Mid-transition: a flight only when motion is on.
      expect(find.byType(Hero), findsWidgets);
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Your lamp, studying'), findsOneWidget);
      nav.currentState!.pop();
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Your lamp, out'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
