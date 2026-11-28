import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/models/history_entry.dart';
import 'package:study_together/services/streak_logic.dart';

final today = DateTime(2026, 11, 24, 15, 30);
DateTime daysAgo(int n, [int hour = 10]) =>
    DateTime(2026, 11, 24 - n, hour); // day arithmetic handles month ends

HistoryEntry entry(DateTime at, bool completed) => HistoryEntry(
    sessionId: 's', startedAt: at, focusMin: 25, breakMin: 5, cycles: 4,
    completed: completed);

void main() {
  test('S1: empty list -> 0', () {
    expect(liveStreak([], today).days, 0);
  });

  test('S2: only today -> 1', () {
    expect(liveStreak([daysAgo(0)], today).days, 1);
  });

  test('S3: today and yesterday -> 2', () {
    expect(liveStreak([daysAgo(0), daysAgo(1)], today).days, 2);
  });

  test('S4: a gap breaks the streak', () {
    // today, yesterday, (gap), 3 days ago
    expect(liveStreak([daysAgo(0), daysAgo(1), daysAgo(3)], today).days, 2);
  });

  test('S5: only yesterday still counts', () {
    expect(liveStreak([daysAgo(1), daysAgo(2)], today).days, 2);
  });

  test('S6: duplicates in one day count once', () {
    expect(liveStreak([daysAgo(0, 8), daysAgo(0, 12), daysAgo(0, 20)], today).days, 1);
  });

  test('S7: incomplete-only days are ignored', () {
    final history = [
      entry(daysAgo(0), true),
      entry(daysAgo(1), false), // ended early: breaks the streak
      entry(daysAgo(2), true),
    ];
    expect(streakFromHistory(history, today), 1);
  });

  test('S8: last completed session two days ago -> 0', () {
    expect(liveStreak([daysAgo(2)], today).days, 0);
  });

  test('S9: streak across a month boundary', () {
    final t = DateTime(2026, 12, 1, 9);
    expect(liveStreak([DateTime(2026, 12, 1), DateTime(2026, 11, 30)], t).days, 2);
  });
}
