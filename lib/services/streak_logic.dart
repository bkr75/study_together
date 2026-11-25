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
    day = DateTime(day.year, day.month, day.day - 1); // safe across month ends/DST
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

/// Same, but straight from history: sessions ended early are ignored.
int streakFromHistory(List<HistoryEntry> history, DateTime today) =>
    currentStreak(
        history.where((h) => h.completed).map((h) => h.startedAt).toList(),
        today);
