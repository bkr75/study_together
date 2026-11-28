import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/services/streak_logic.dart';

// Live streak: rest nights and the room that grows (DESIGN.md 18).

final today = DateTime(2026, 11, 27, 20);
DateTime ago(int n) => DateTime(2026, 11, 27 - n, 18);
List<DateTime> run(int from, int to) => [
  for (var i = from; i <= to; i++) ago(i),
];

void main() {
  test('L1: a plain streak while no rest night is earned', () {
    for (final (days, want) in [
      (<DateTime>[], 0),
      ([ago(0)], 1),
      ([ago(0), ago(1)], 2),
      ([ago(0), ago(1), ago(3)], 2), // a gap breaks it
      ([ago(1), ago(2)], 2), // no session yet today is not "missed"
      ([ago(2)], 0), // yesterday missed, no rest night
    ]) {
      expect(liveStreak(days, today).days, want);
    }
  });

  test('L2: 7 days in a row earn one rest night', () {
    final s = liveStreak(run(0, 6), today);
    expect(s.days, 7);
    expect(s.restsLeft, 1);
    expect(liveStreak(run(0, 5), today).restsLeft, 0); // 6 days: none yet
  });

  test('L3: a missed day spends the rest night; the streak survives', () {
    // 7 days (8..14 ago), missed 7 ago, then 6..0 ago.
    final s = liveStreak([...run(8, 14), ...run(0, 6)], today);
    expect(s.days, 14); // the missed day does not add
    expect(s.restsLeft, 1); // spent one, earned one again with 7 more days
  });

  test('L4: a missed day without a rest night breaks the streak', () {
    final s = liveStreak([...run(3, 5), ...run(0, 1)], today); // gap at 2
    expect(s.days, 2);
    expect(s.restsLeft, 0);
  });

  test('L5: at most 2 rest nights are held', () {
    expect(liveStreak(run(0, 29), today).restsLeft, maxRests);
  });

  test('L6: no session yet today is not a missed day', () {
    final s = liveStreak(run(1, 7), today); // 1..7 ago, nothing today
    expect(s.days, 7);
    expect(s.restsLeft, 1);
  });

  test('L7: room items appear at 1, 3, 7, 14 and 30 days', () {
    expect(roomItems(0), isEmpty);
    expect(roomItems(1), {RoomItem.tea});
    expect(roomItems(3), {RoomItem.tea, RoomItem.plant});
    expect(roomItems(13), {RoomItem.tea, RoomItem.plant, RoomItem.shelf});
    expect(roomItems(30), RoomItem.values.toSet());
  });

  test('L8: the new item of the day and the next one', () {
    expect(newRoomItem(7), RoomItem.shelf);
    expect(newRoomItem(8), isNull);
    expect(nextRoomItem(5), (RoomItem.shelf, 2));
    expect(nextRoomItem(30), isNull);
  });
}
