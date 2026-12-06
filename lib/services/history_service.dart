import '../models/history_entry.dart';
import '../models/session_model.dart';
import 'database_provider.dart';
import 'flame_logic.dart';
import 'streak_logic.dart';

/// My history, newest first.
Stream<List<HistoryEntry>> watchHistory(String uid) =>
    database.ref('users/$uid/history').onValue.map((event) {
      final list = event.snapshot.children
          .map((c) => HistoryEntry.fromMap(c.key!, c.value as Map))
          .toList();
      list.sort((a, b) => b.startedAt.compareTo(a.startedAt));
      return list;
    });

/// My own current streak, read once from MY history only.
Future<int> myStreak(String uid) async {
  final snap = await database.ref('users/$uid/history').get();
  final list =
      snap.children.map((c) => HistoryEntry.fromMap(c.key!, c.value as Map));
  return streakFromHistory(list.toList(), DateTime.now());
}

/// Used to warn a guest before signing in replaces them.
Future<bool> hasHistory(String uid) async =>
    (await database.ref('users/$uid/history').get()).exists;

/// Uses set() on a fixed path (not push), so writing twice for the same
/// session just overwrites the same entry: one entry per user per session.
Future<void> saveHistory(String uid, String sessionId, SessionModel s,
        {required bool completed}) =>
    database.ref('users/$uid/history/$sessionId').set({
      'startedAt':
          (s.startedAt ?? DateTime.now()).millisecondsSinceEpoch,
      'focusMin': s.focusMin,
      'breakMin': s.breakMin,
      'cycles': s.cycles,
      'completed': completed,
      // My intent, if I chose one (DESIGN.md 16). The outcome is added later
      // by setMyOutcome with update(), after the check-in on Summary.
      if (s.intents[uid] != null) 'intent': s.intents[uid],
      // Twin star in the night sky: a full session where nobody left.
      // (Not in a study hall: nobody's absences are tracked there.)
      if (completed) 'steady': !s.hall && steadyFlame(s.members, s.awayCount),
      // Buddy streak (Phase 11.1): who I studied with (anonymous uid). A hall
      // has two others, so it counts for no one's buddy streak.
      if (!s.hall && s.partnerOf(uid) != null) 'partner': s.partnerOf(uid),
    });
