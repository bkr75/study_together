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

/// Same, but straight from history: sessions ended early are ignored.
int streakFromHistory(List<HistoryEntry> history, DateTime today) =>
    currentStreak(
        history.where((h) => h.completed).map((h) => h.startedAt).toList(),
        today);
