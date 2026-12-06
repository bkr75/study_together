// PURE Dart: no Firebase. Weekly pact (Phase 12.2): two friends agree on how
// many sessions to finish TOGETHER this week. The goal is shared
// (pacts/{pactId}); the progress is not stored anywhere: each phone counts it
// from its own history (every session stores who the partner was), and both
// histories hold the same sessions, so both phones show the same number.
import '../models/history_entry.dart';

const pactMinGoal = 1;
const pactMaxGoal = 7;

bool validPactGoal(Object? v) =>
    v is int && v >= pactMinGoal && v <= pactMaxGoal;

/// The goal of a pact and who set it last.
class Pact {
  final int goal;
  final String by; // uid of the friend who set (or changed) it
  const Pact(this.goal, this.by);
}

/// One id for both friends: the two uids in alphabetical order joined by "_".
/// Firebase uids have no underscore, so the rules can tell the two apart.
String pactId(String a, String b) => a.compareTo(b) <= 0 ? '${a}_$b' : '${b}_$a';

/// Monday 00:00 (local) of the week that [now] is in. A week runs Mon-Sun.
DateTime weekStart(DateTime now) {
  final l = now.toLocal();
  return DateTime(l.year, l.month, l.day - (l.weekday - 1));
}

/// Sessions I COMPLETED with [friend] since Monday. An ended-early session
/// does not count, and neither does one with someone else.
int pactProgress(List<HistoryEntry> history, String friend, DateTime now) {
  final start = weekStart(now);
  return history
      .where((h) =>
          h.completed && h.partner == friend && !h.startedAt.isBefore(start))
      .length;
}

/// "1 of 3 this week", "Pact kept: 3 of 3" (more than the goal still reads
/// as kept).
String pactLine(int progress, int goal) => progress >= goal
    ? 'Pact kept: $progress of $goal'
    : '$progress of $goal this week';

/// What is left, in words: "2 more to go", or null when the pact is kept.
String? pactToGo(int progress, int goal) {
  final left = goal - progress;
  return left <= 0 ? null : '$left more to go';
}
