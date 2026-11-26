// PURE Dart: no Firebase.
import '../models/history_entry.dart';

/// Consecutive calendar days (local time) with a completed session, counting
/// back from today, or from yesterday if today has none yet.
int currentStreak(List<DateTime> completedDays, DateTime today) {
  DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);
  // A set makes duplicate days count once.
  final days = completedDays.map(dayOf).toSet();

  var day = dayOf(today);
  if (!days.contains(day)) {
    day = DateTime(day.year, day.month, day.day - 1); // yesterday still counts
  }
  var streak = 0;
  while (days.contains(day)) {
    streak++;
    day = DateTime(
      day.year,
      day.month,
      day.day - 1,
    ); // safe across month ends/DST
  }
  return streak;
}

/// Longest run of consecutive days ever (for badges: once earned, a badge
/// stays even after the current streak breaks).
int longestStreak(List<DateTime> completedDays) {
  final days =
      completedDays
          .map((d) => DateTime(d.year, d.month, d.day))
          .toSet()
          .toList()
        ..sort();
  var best = 0, run = 0;
  DateTime? prev;
  for (final d in days) {
    final next = prev == null
        ? null
        : DateTime(prev.year, prev.month, prev.day + 1);
    run = (d == next) ? run + 1 : 1;
    if (run > best) best = run;
    prev = d;
  }
  return best;
}

/// Live streak (DESIGN.md 18): the streak plus "rest nights". Every 7
/// study days in a row earn one rest night (at most 2 held). A missed day
/// spends one instead of breaking the streak (the streak does not grow on
/// it). With no rest night left, a missed day breaks the streak and the
/// rest nights go with it. Today without a session yet is not "missed".
class StreakState {
  final int days;
  final int restsLeft;
  const StreakState(this.days, this.restsLeft);
}

const maxRests = 2;

StreakState liveStreak(List<DateTime> completedDays, DateTime today) {
  DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);
  final days = completedDays.map(dayOf).toSet();
  if (days.isEmpty) return const StreakState(0, 0);
  final end = dayOf(today);
  var d = days.reduce((a, b) => a.isBefore(b) ? a : b);
  var streak = 0, rests = 0, sinceEarn = 0;
  while (!d.isAfter(end)) {
    if (days.contains(d)) {
      streak++;
      sinceEarn++;
      if (sinceEarn == 7) {
        rests = rests < maxRests ? rests + 1 : rests;
        sinceEarn = 0;
      }
    } else if (d != end) {
      if (streak > 0 && rests > 0) {
        rests--; // a rest night covers it
      } else {
        streak = 0;
        rests = 0;
        sinceEarn = 0;
      }
    }
    d = DateTime(d.year, d.month, d.day + 1); // safe across months/DST
  }
  return StreakState(streak, rests);
}

/// Completed sessions only (ended early do not count), with rest nights.
StreakState liveStreakFromHistory(List<HistoryEntry> history, DateTime today) =>
    liveStreak(
      history.where((h) => h.completed).map((h) => h.startedAt).toList(),
      today,
    );

/// The streak number used everywhere (Home, Summary, shared with the
/// partner): the live streak, so a rest night keeps it alive.
int streakFromHistory(List<HistoryEntry> history, DateTime today) =>
    liveStreakFromHistory(history, today).days;

/// Things that appear in my room as the streak grows (DESIGN.md 18).
enum RoomItem { tea, plant, shelf, brassLamp, city }

/// Day each item appears (and stays while the streak lasts).
const roomItemDay = {
  RoomItem.tea: 1,
  RoomItem.plant: 3,
  RoomItem.shelf: 7,
  RoomItem.brassLamp: 14,
  RoomItem.city: 30,
};

const roomItemName = {
  RoomItem.tea: 'a cup of tea',
  RoomItem.plant: 'a small plant',
  RoomItem.shelf: 'a shelf of books',
  RoomItem.brassLamp: 'a brass lamp',
  RoomItem.city: 'city lights in your window',
};

Set<RoomItem> roomItems(int streak) => {
  for (final e in roomItemDay.entries)
    if (streak >= e.value) e.key,
};

/// The item that appeared exactly at this streak (null if none did).
RoomItem? newRoomItem(int streak) {
  for (final e in roomItemDay.entries) {
    if (e.value == streak) return e.key;
  }
  return null;
}

/// The next item and how many more days it needs (null after the last).
(RoomItem, int)? nextRoomItem(int streak) {
  for (final e in roomItemDay.entries) {
    if (e.value > streak) return (e.key, e.value - streak);
  }
  return null;
}
