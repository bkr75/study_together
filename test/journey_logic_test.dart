import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/models/history_entry.dart';
import 'package:study_together/services/history_logic.dart';

// 26 Nov 2026 is a Thursday; the week is Mon 23 Nov .. Sun 29 Nov.
HistoryEntry at(DateTime start, {bool completed = true, int focus = 25}) =>
    HistoryEntry(
        sessionId: 's',
        startedAt: start,
        focusMin: focus,
        breakMin: 5,
        cycles: 2,
        completed: completed);

void main() {
  final thu = DateTime(2026, 11, 26, 15);

  test('J1: empty history -> zero sessions and zero minutes', () {
    for (final r in StatsRange.values) {
      expect(entriesIn(const [], r, thu), isEmpty);
      expect(minutesPerDay(const [], r, thu).every((m) => m == 0), isTrue);
    }
    expect(minutesPerDay(const [], StatsRange.week, thu).length, 7);
    expect(minutesPerDay(const [], StatsRange.month, thu).length, 30); // Nov
  });

  test('J2: midnight boundary for the Day view', () {
    final justAfter = DateTime(2026, 11, 26, 0, 0, 30);
    final h = [
      at(DateTime(2026, 11, 25, 23, 59, 59)), // yesterday
      at(DateTime(2026, 11, 26)), // exactly midnight = today
    ];
    expect(entriesIn(h, StatsRange.day, justAfter).length, 1);
    expect(minutesPerDay(h, StatsRange.day, justAfter), [50]);
  });

  test('J3: week starts on Monday', () {
    expect(rangeStart(StatsRange.week, thu), DateTime(2026, 11, 23));
    final sundayNight = DateTime(2026, 11, 29, 23, 59);
    final h = [
      at(DateTime(2026, 11, 22, 23, 59)), // Sunday before: previous week
      at(DateTime(2026, 11, 23)), // Monday 00:00: this week, first bar
      at(DateTime(2026, 11, 29, 22)), // Sunday: this week, last bar
    ];
    expect(minutesPerDay(h, StatsRange.week, sundayNight),
        [50, 0, 0, 0, 0, 0, 50]);
    // A Monday is the first day of its own week.
    expect(rangeStart(StatsRange.week, DateTime(2026, 11, 30, 8)),
        DateTime(2026, 11, 30));
  });

  test('J4: month edges, leap February and year change', () {
    expect(rangeDays(StatsRange.month, DateTime(2028, 2, 10)), 29); // leap
    expect(rangeDays(StatsRange.month, DateTime(2027, 2, 10)), 28);
    expect(rangeDays(StatsRange.month, DateTime(2027, 1, 31)), 31);
    final jan = DateTime(2027, 1, 15);
    final h = [
      at(DateTime(2026, 12, 31, 23, 59)), // last year: not counted
      at(DateTime(2027, 1, 1)), // first bar
      at(DateTime(2027, 1, 31, 23)), // last bar
    ];
    final m = minutesPerDay(h, StatsRange.month, jan);
    expect(m.first, 50);
    expect(m.last, 50);
    expect(m.fold(0, (a, b) => a + b), 100);
  });

  test('J5: week across a month and year end', () {
    // Thu 31 Dec 2026 -> week Mon 28 Dec .. Sun 3 Jan 2027.
    final keys = rangeKeys(StatsRange.week, DateTime(2026, 12, 31));
    expect(keys.first, '2026-12-28');
    expect(keys.last, '2027-01-03');
    expect(keys.length, 7);
  });

  test('J6: date keys are zero-padded and timezone-safe', () {
    expect(dateKey(DateTime(2027, 3, 5, 23, 59)), '2027-03-05');
    // A UTC instant gets the key of its LOCAL date, whatever the zone.
    final utc = DateTime.utc(2027, 3, 5, 12);
    expect(dateKey(utc), dateKey(utc.toLocal()));
    // Day keys of a month are unique and consecutive even across a
    // daylight-saving change (late March in Europe).
    final march = rangeKeys(StatsRange.month, DateTime(2027, 3, 20));
    expect(march.length, 31);
    expect(march.toSet().length, 31);
    expect(march[27], '2027-03-28');
    expect(march[28], '2027-03-29');
  });

  test('J7: minutes count completed sessions only; counts include all', () {
    final h = [
      at(DateTime(2026, 11, 26, 9)),
      at(DateTime(2026, 11, 26, 11), completed: false),
    ];
    expect(entriesIn(h, StatsRange.day, thu).length, 2);
    expect(minutesPerDay(h, StatsRange.day, thu), [50]);
  });
}
