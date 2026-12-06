import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/models/history_entry.dart';
import 'package:study_together/services/pact_logic.dart';

HistoryEntry _h(DateTime at, String? partner, {bool done = true}) => HistoryEntry(
      sessionId: '${at.toIso8601String()}$partner',
      startedAt: at,
      focusMin: 25,
      breakMin: 5,
      cycles: 4,
      completed: done,
      partner: partner,
    );

void main() {
  // Saturday 5 Dec 2026: this week started on Monday 30 Nov.
  final now = DateTime(2026, 12, 5, 21, 30);

  test('PA1: the pact id is the same for both friends', () {
    expect(pactId('bbb', 'aaa'), 'aaa_bbb');
    expect(pactId('aaa', 'bbb'), 'aaa_bbb');
  });

  test('PA2: the week starts on Monday 00:00 (also on a Sunday and a Monday)', () {
    expect(weekStart(now), DateTime(2026, 11, 30));
    expect(weekStart(DateTime(2026, 12, 6, 23, 59)), DateTime(2026, 11, 30)); // Sun
    expect(weekStart(DateTime(2026, 12, 7, 0, 0)), DateTime(2026, 12, 7)); // Mon
  });

  test('PA3: progress counts only completed sessions with that friend this week', () {
    final history = [
      _h(DateTime(2026, 12, 4, 20), 'sara'), // counts
      _h(DateTime(2026, 12, 1, 9), 'sara'), // counts
      _h(DateTime(2026, 11, 29, 22), 'sara'), // Sunday before: last week
      _h(DateTime(2026, 12, 3, 10), 'sara', done: false), // ended early
      _h(DateTime(2026, 12, 2, 10), 'omar'), // someone else
      _h(DateTime(2026, 12, 2, 11), null), // no partner stored
      _h(DateTime(2026, 11, 30, 0, 0), 'sara'), // Monday 00:00 sharp counts
    ];
    expect(pactProgress(history, 'sara', now), 3);
    expect(pactProgress(history, 'omar', now), 1);
    expect(pactProgress(history, 'nobody', now), 0);
  });

  test('PA4: goal range and the words', () {
    expect(validPactGoal(1), true);
    expect(validPactGoal(7), true);
    expect(validPactGoal(0), false);
    expect(validPactGoal(8), false);
    expect(validPactGoal('3'), false);
    expect(validPactGoal(2.5), false);
    expect(pactLine(1, 3), '1 of 3 this week');
    expect(pactLine(3, 3), 'Pact kept: 3 of 3');
    expect(pactLine(4, 3), 'Pact kept: 4 of 3');
    expect(pactToGo(1, 3), '2 more to go');
    expect(pactToGo(3, 3), isNull);
  });
}
