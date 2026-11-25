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
