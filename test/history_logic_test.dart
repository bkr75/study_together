import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/models/history_entry.dart';
import 'package:study_together/services/history_logic.dart';

void main() {
  finishedPercentTests();
  test('H1: partner state ended -> save', () {
    expect(shouldSaveEndedEarly('active', 'ended'), isTrue);
  });

  test('H2: session status ended -> save', () {
    expect(shouldSaveEndedEarly('ended', 'studying'), isTrue);
  });

  test('H3: completed session -> never save as ended early', () {
    expect(shouldSaveEndedEarly('completed', 'ended'), isFalse);
    expect(shouldSaveEndedEarly('completed', 'studying'), isFalse);
  });

  test('H4: active and partner still there -> no save', () {
    expect(shouldSaveEndedEarly('active', 'studying'), isFalse);
    expect(shouldSaveEndedEarly('active', 'break'), isFalse);
    expect(shouldSaveEndedEarly('active', null), isFalse);
  });

  HistoryEntry entry(int focus, int cycles, bool completed) => HistoryEntry(
      sessionId: 's',
      startedAt: DateTime(2026, 11, 24),
      focusMin: focus,
      breakMin: 5,
      cycles: cycles,
      completed: completed);

  test('H5: focused minutes count completed sessions only', () {
    expect(focusedMinutes([]), 0);
    expect(
        focusedMinutes(
            [entry(25, 4, true), entry(50, 2, true), entry(25, 4, false)]),
        200);
  });

  group('focusMinutesByDay (7-day chart)', () {
    HistoryEntry at(DateTime start, {bool completed = true}) => HistoryEntry(
        sessionId: 's',
        startedAt: start,
        focusMin: 25,
        breakMin: 5,
        cycles: 4,
        completed: completed);
    final now = DateTime(2026, 12, 2, 20); // Wednesday evening

    test('H8: no history -> seven zeros', () {
      expect(focusMinutesByDay([], now), [0, 0, 0, 0, 0, 0, 0]);
    });
    test('H9: today is the last bar, 6 days ago the first; same day adds up',
        () {
      final h = [
        at(DateTime(2026, 12, 2, 8)),
        at(DateTime(2026, 12, 2, 23, 59)),
        at(DateTime(2026, 11, 26, 0, 1)),
      ];
      expect(focusMinutesByDay(h, now), [100, 0, 0, 0, 0, 0, 200]);
    });
    test('H10: ended-early and older than 7 days are not counted', () {
      final h = [
        at(DateTime(2026, 12, 1), completed: false),
        at(DateTime(2026, 11, 25, 23, 59)), // 7 days ago
      ];
      expect(focusMinutesByDay(h, now), [0, 0, 0, 0, 0, 0, 0]);
    });
    test('H11: works across a month end (30 Nov -> yesterday bar)', () {
      final h = [at(DateTime(2026, 11, 30, 12)), at(DateTime(2026, 12, 1, 12))];
      expect(focusMinutesByDay(h, now), [0, 0, 0, 0, 100, 100, 0]);
    });
  });

  test('H6: minutes are formatted as in the design', () {
    expect(formatMinutes(0), '0m');
    expect(formatMinutes(59), '59m');
    expect(formatMinutes(60), '1h 0m');
    expect(formatMinutes(400), '6h 40m');
  });

  test('H7: day label is Today, Yesterday or a short date', () {
    final now = DateTime(2026, 12, 1, 9);
    expect(dayLabel(DateTime(2026, 12, 1, 23, 59), now), 'Today');
    expect(dayLabel(DateTime(2026, 11, 30, 0, 1), now), 'Yesterday');
    expect(dayLabel(DateTime(2026, 11, 29), now), '29 Nov');
  });
}

void finishedPercentTests() {
  HistoryEntry e(bool completed) => HistoryEntry(
    sessionId: 'x',
    startedAt: DateTime(2026, 11, 20),
    focusMin: 25,
    breakMin: 5,
    cycles: 4,
    completed: completed,
  );
  test('H20: empty history -> 0, no division by zero', () {
    expect(finishedPercent([]), 0);
  });
  test('H21: 2 finished of 3 -> 67; all finished -> 100; none -> 0', () {
    expect(finishedPercent([e(true), e(true), e(false)]), 67);
    expect(finishedPercent([e(true)]), 100);
    expect(finishedPercent([e(false), e(false)]), 0);
  });
}
