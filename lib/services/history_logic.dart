// PURE Dart: no Firebase.
import '../models/history_entry.dart';

/// True when I am still in the session but my partner left (or the session was
/// ended): then I get an "ended early" history entry. A normal finish
/// ("completed") is saved elsewhere as completed: true and never counts.
bool shouldSaveEndedEarly(String? status, String? partnerState) =>
    status != 'completed' && (status == 'ended' || partnerState == 'ended');

/// Minutes of focus in COMPLETED sessions only (an ended-early session has no
/// record of when it stopped, so it is not counted).
int focusedMinutes(List<HistoryEntry> history) => history
    .where((h) => h.completed)
    .fold(0, (sum, h) => sum + h.focusMin * h.cycles);

/// Share of sessions that were finished (not ended early), 0-100. An empty
/// list gives 0, never a division by zero.
int finishedPercent(List<HistoryEntry> history) => history.isEmpty
    ? 0
    : (100 * history.where((h) => h.completed).length / history.length).round();

/// Focus minutes per day for the last 7 calendar days (local time):
/// index 0 = six days ago, index 6 = today. Same rule as [focusedMinutes]:
/// completed sessions only, counted on the day they started.
List<int> focusMinutesByDay(List<HistoryEntry> history, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final minutes = List.filled(7, 0);
  for (final h in history.where((h) => h.completed)) {
    final day = DateTime(h.startedAt.year, h.startedAt.month, h.startedAt.day);
    // Calendar-day difference; rounding absorbs the 1-hour DST shift.
    final ago = (today.difference(day).inHours / 24).round();
    if (ago >= 0 && ago < 7) minutes[6 - ago] += h.focusMin * h.cycles;
  }
  return minutes;
}

/// 400 -> "6h 40m", 25 -> "25m", 120 -> "2h 0m".
String formatMinutes(int minutes) =>
    minutes < 60 ? '${minutes}m' : '${minutes ~/ 60}h ${minutes % 60}m';

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];

/// Group heading for a history row: "Today", "Yesterday" or "24 Nov".
String dayLabel(DateTime day, DateTime now) {
  final d = DateTime(day.year, day.month, day.day);
  final today = DateTime(now.year, now.month, now.day);
  if (d == today) return 'Today';
  if (d == DateTime(today.year, today.month, today.day - 1)) return 'Yesterday';
  return '${day.day} ${_months[day.month - 1]}';
}

// ---- Journey statistics (DESIGN.md 11.6): Day / Week / Month -------------
// Days are compared as calendar-date keys and built with DateTime(y, m, d+n),
// never by adding Duration(hours: 24), so midnight and daylight-saving
// changes cannot move a session into the wrong day.

enum StatsRange { day, week, month }

String _two(int n) => n.toString().padLeft(2, '0');

/// "2026-11-26": the LOCAL calendar date of [t] (a UTC time is converted).
String dateKey(DateTime t) {
  final l = t.toLocal();
  return '${l.year}-${_two(l.month)}-${_two(l.day)}';
}

/// First day of the range that contains [now]: today, the Monday of this
/// week (weeks start on Monday), or the 1st of this month. Local midnight.
DateTime rangeStart(StatsRange range, DateTime now) {
  final l = now.toLocal();
  return switch (range) {
    StatsRange.day => DateTime(l.year, l.month, l.day),
    StatsRange.week => DateTime(l.year, l.month, l.day - (l.weekday - 1)),
    StatsRange.month => DateTime(l.year, l.month, 1),
  };
}

/// Number of calendar days in the range (1, 7, or 28-31).
int rangeDays(StatsRange range, DateTime now) {
  final l = now.toLocal();
  return switch (range) {
    StatsRange.day => 1,
    StatsRange.week => 7,
    StatsRange.month => DateTime(l.year, l.month + 1, 0).day, // day 0 = last day
  };
}

/// Date keys of every day in the range, oldest first.
List<String> rangeKeys(StatsRange range, DateTime now) {
  final s = rangeStart(range, now);
  return [
    for (var i = 0; i < rangeDays(range, now); i++)
      dateKey(DateTime(s.year, s.month, s.day + i)),
  ];
}

/// History entries (completed or not) that started on a day in the range.
List<HistoryEntry> entriesIn(
    List<HistoryEntry> history, StatsRange range, DateTime now) {
  final keys = rangeKeys(range, now).toSet();
  return history.where((h) => keys.contains(dateKey(h.startedAt))).toList();
}

/// Focus minutes per day of the range, oldest first. Same rule as
/// [focusedMinutes]: completed sessions only, on the day they started.
List<int> minutesPerDay(
    List<HistoryEntry> history, StatsRange range, DateTime now) {
  final keys = rangeKeys(range, now);
  final index = {for (final (i, k) in keys.indexed) k: i};
  final minutes = List.filled(keys.length, 0);
  for (final h in history.where((h) => h.completed)) {
    final i = index[dateKey(h.startedAt)];
    if (i != null) minutes[i] += h.focusMin * h.cycles;
  }
  return minutes;
}
