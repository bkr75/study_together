// PURE Dart: no Firebase. Badges are computed on the phone from history,
// so nothing extra is stored in the database.
import '../models/history_entry.dart';
import 'history_logic.dart';
import 'streak_logic.dart';

class BadgeDef {
  final String id;
  final String title;
  final String hint; // how to earn it (shown while locked)
  const BadgeDef(this.id, this.title, this.hint);
}

const badges = [
  BadgeDef('first', 'First session', 'Complete a session'),
  BadgeDef('streak3', '3-day streak', 'Study 3 days in a row'),
  BadgeDef('ten', '10 sessions', 'Complete 10 sessions'),
  BadgeDef('deep', 'Deep focus', 'Complete a 50 / 10 session'),
  BadgeDef('hours5', '5 hours', 'Focus for 5 hours in total'),
];

/// Ids of the earned badges. Only completed sessions count (same rule as
/// the streak and the "Focused" total).
Set<String> earnedBadges(List<HistoryEntry> history) {
  final done = history.where((h) => h.completed).toList();
  return {
    if (done.isNotEmpty) 'first',
    if (longestStreak([for (final h in done) h.startedAt]) >= 3) 'streak3',
    if (done.length >= 10) 'ten',
    if (done.any((h) => h.presetId == '50-10')) 'deep',
    if (focusedMinutes(history) >= 300) 'hours5',
  };
}

/// The closest badge still locked, with how far along I am (Journey shows it
/// as a progress bar). null when every badge is earned.
class Milestone {
  final BadgeDef badge;
  final int progress; // never above goal
  final int goal;
  const Milestone(this.badge, this.progress, this.goal);
  double get fraction => goal == 0 ? 1 : progress / goal;
}

/// First locked badge in the list order of [badges]. Progress uses the same
/// completed-only rule as [earnedBadges]; hours5 is counted in minutes.
Milestone? nextMilestone(List<HistoryEntry> history) {
  final earned = earnedBadges(history);
  final done = history.where((h) => h.completed).toList();
  final progress = {
    'first': (done.length, 1),
    'streak3': (longestStreak([for (final h in done) h.startedAt]), 3),
    'ten': (done.length, 10),
    'deep': (done.where((h) => h.presetId == '50-10').length, 1),
    'hours5': (focusedMinutes(history), 300),
  };
  for (final b in badges) {
    if (earned.contains(b.id)) continue;
    final (p, goal) = progress[b.id]!;
    return Milestone(b, p > goal ? goal : p, goal);
  }
  return null;
}
