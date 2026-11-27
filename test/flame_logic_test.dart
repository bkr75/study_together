import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/services/flame_logic.dart';
import 'package:study_together/models/history_entry.dart';
import 'package:study_together/models/session_model.dart';
import 'package:study_together/services/glow_logic.dart';
import 'package:study_together/services/sky_logic.dart';
import 'package:study_together/services/timer_logic.dart';
import 'package:study_together/widgets/lamp.dart' show flickerAt;

// Shared flame (DESIGN.md 17).

void main() {
  const t0 = 1000000; // a server time in ms

  test('F1: leaving counts only during focus, after the 3-2-1', () {
    expect(shouldMarkAway(Phase.focus, igniting: false), isTrue);
    expect(shouldMarkAway(Phase.focus, igniting: true), isFalse);
    expect(shouldMarkAway(Phase.rest, igniting: false), isFalse);
    expect(shouldMarkAway(Phase.finished, igniting: false), isFalse);
  });

  test('F2: the partner sees a flicker only after the 10 s grace', () {
    expect(isFlickering('away', t0, t0 + 9999), isFalse);
    expect(isFlickering('away', t0, t0 + 10000), isTrue); // exactly 10 s
    expect(isFlickering('away', null, t0 + 60000), isFalse); // no time yet
    expect(isFlickering('studying', t0, t0 + 60000), isFalse);
  });

  test('F3: inside the grace an away lamp still shows studying', () {
    expect(shownState('away', t0, t0 + 3000), 'studying');
    expect(shownState('away', t0, t0 + 15000), 'away');
    expect(shownState('break', t0, t0 + 15000), 'break');
    expect(shownState('ended', null, t0), 'ended');
    expect(shownState(null, null, t0), isNull);
  });

  test('F4: an absence counts from 10 s', () {
    expect(countsAsAway(const Duration(seconds: 9)), isFalse);
    expect(countsAsAway(const Duration(seconds: 10)), isTrue);
    expect(countsAsAway(const Duration(minutes: 5)), isTrue);
  });

  test('F5: twin star only when every member stayed', () {
    expect(steadyFlame(['a', 'b'], const {}), isTrue);
    expect(steadyFlame(['a', 'b'], const {'a': 0, 'b': 0}), isTrue);
    expect(steadyFlame(['a', 'b'], const {'b': 1}), isFalse);
    expect(steadyFlame(const [], const {}), isFalse);
  });

  test('F6: steady minutes are whole minutes and never negative', () {
    final since = DateTime(2026, 11, 27, 10);
    expect(steadyMinutes(since, DateTime(2026, 11, 27, 10, 18, 59)), 18);
    expect(steadyMinutes(since, DateTime(2026, 11, 27, 9, 59)), 0);
  });

  test('F7: a flickering lamp wavers between 35% and 100%, unevenly', () {
    final values = [for (var i = 0; i <= 1000; i++) flickerAt(i / 1000)];
    for (final v in values) {
      expect(v, inInclusiveRange(0.35, 1.0));
    }
    // Not a smooth pulse: it changes direction many times in one loop.
    var turns = 0;
    for (var i = 2; i < values.length; i++) {
      final a = values[i - 1] - values[i - 2], b = values[i] - values[i - 1];
      if (a.sign != b.sign && a != 0 && b != 0) turns++;
    }
    expect(turns, greaterThan(20));
  });

  test('F8: "away" is a dim flickering glow, its own chip and spoken text', () {
    final g = glowFor('away');
    expect(g.level, 0.3);
    expect(g.tint, GlowTint.flicker);
    expect(
      progressLabel(const Duration(minutes: 5), 'away'),
      '5 minutes 0 seconds remaining, partner away from the app',
    );
  });

  test('F9: the session reads awaySince/awayCount; bad values skipped', () {
    final s = SessionModel.fromMap({
      'members': {'a': true, 'b': true},
      'focusMin': 25,
      'breakMin': 5,
      'cycles': 4,
      'startedAt': 1000,
      'status': 'active',
      'states': {'a': 'away'},
      'awaySince': {'a': 5000, 'b': 'x'},
      'awayCount': {'a': 2},
    });
    expect(s.awaySince, {'a': 5000});
    expect(s.awayCount, {'a': 2});
    expect(steadyFlame(s.members, s.awayCount), isFalse);
  });

  test('F10: a steady full session becomes a twin star in the sky', () {
    HistoryEntry h(String id, {required bool done, bool steady = false}) =>
        HistoryEntry(
          sessionId: id,
          startedAt: DateTime(2026, 11, 27),
          focusMin: 25,
          breakMin: 5,
          cycles: 4,
          completed: done,
          steady: steady,
        );
    final stars = skyStars([
      h('a', done: true, steady: true),
      h('b', done: true),
      h('c', done: false, steady: true), // ended early: never a twin
    ]);
    expect(stars.map((s) => s.twin), [true, false, false]);
  });

  test('F11: calm session hides the extras only during quiet focus', () {
    bool shown({
      bool focus = true,
      bool igniting = false,
      bool touched = false,
      bool reader = false,
    }) => controlsShown(
      focus: focus,
      igniting: igniting,
      recentlyTouched: touched,
      screenReader: reader,
    );
    expect(shown(), isFalse); // focus, lit, untouched for 5 s: calm
    expect(shown(touched: true), isTrue);
    expect(shown(focus: false), isTrue); // break: always shown
    expect(shown(igniting: true), isTrue); // 3-2-1
    expect(shown(reader: true), isTrue); // screen reader: never hidden
    expect(calmAfter, const Duration(seconds: 5));
  });
}
