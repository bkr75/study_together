import 'quick_messages.dart';
import 'session_extras.dart';

/// Plain-Dart view of sessions/{id} (section 5).
class SessionModel {
  final List<String> members;
  final int focusMin;
  final int breakMin;
  final int cycles;
  final DateTime? startedAt; // null for a moment right after creation
  final String status; // "active" | "ended"
  final String? endedBy;
  final Map<String, String> states; // uid -> studying | break | ended
  final Map<String, int> streaks; // uid -> streak in days (just a number)
  final Map<String, String> names; // uid -> nickname (account users only)
  final Map<String, bool> quickEnabled; // uid -> opted in to quick messages (FR5)
  final Map<String, QuickMessage> quick; // uid -> latest quick message only
  // DESIGN.md 16: fixed ids only (session_extras.dart), each written once.
  final Map<String, String> intents; // uid -> what they are working on
  final Map<String, String> outcomes; // uid -> how it went (own check-in)
  final Map<String, String> kudos; // uid -> the thank-you THEY sent
  // DESIGN.md 17 (shared flame).
  final Map<String, int> awaySince; // uid -> server ms when they left the app
  final Map<String, int> awayCount; // uid -> absences that counted (> 10 s)
  // Study hall (Phase 12.3): 3 students in one session. There is no single
  // "partner", so the buddy streak and the twin star skip such sessions.
  final bool hall;

  SessionModel({
    this.hall = false,
    this.awaySince = const {},
    this.awayCount = const {},
    this.intents = const {},
    this.outcomes = const {},
    this.kudos = const {},
    required this.members,
    required this.focusMin,
    required this.breakMin,
    required this.cycles,
    required this.startedAt,
    required this.status,
    required this.endedBy,
    required this.states,
    required this.streaks,
    this.names = const {},
    required this.quickEnabled,
    required this.quick,
  });

  factory SessionModel.fromMap(Map data) {
    final started = data['startedAt'];
    return SessionModel(
      hall: data['hall'] == true,
      intents: validPerUid(data['intents'], isIntent),
      outcomes: validPerUid(data['outcomes'], isOutcome),
      kudos: validPerUid(data['kudos'], isKudos),
      awaySince: _ints(data['awaySince']),
      awayCount: _ints(data['awayCount']),
      members: ((data['members'] as Map?) ?? {}).keys.cast<String>().toList(),
      focusMin: data['focusMin'] as int,
      breakMin: data['breakMin'] as int,
      cycles: data['cycles'] as int,
      startedAt: started is int
          ? DateTime.fromMillisecondsSinceEpoch(started)
          : null,
      status: (data['status'] as String?) ?? 'active',
      endedBy: data['endedBy'] as String?,
      states: ((data['states'] as Map?) ?? {})
          .map((k, v) => MapEntry(k as String, v as String)),
      streaks: ((data['streaks'] as Map?) ?? {})
          .map((k, v) => MapEntry(k as String, (v as num).toInt())),
      names: {
        for (final e in ((data['names'] as Map?) ?? {}).entries)
          if (e.value is String) e.key as String: e.value as String,
      },
      quickEnabled: ((data['quickEnabled'] as Map?) ?? {})
          .map((k, v) => MapEntry(k as String, v == true)),
      // Skip malformed entries instead of crashing the session screen.
      quick: {
        for (final e in ((data['quick'] as Map?) ?? {}).entries)
          if (e.value is Map && e.value['code'] is String && e.value['ts'] is num)
            e.key as String: QuickMessage(
                e.value['code'] as String, (e.value['ts'] as num).toInt()),
      },
    );
  }

  /// A per-uid map of numbers; anything that is not a number is skipped.
  static Map<String, int> _ints(Object? raw) => {
        if (raw is Map)
          for (final e in raw.entries)
            if (e.key is String && e.value is num)
              e.key as String: (e.value as num).toInt(),
      };

  /// The other member's uid (null if not found).
  String? partnerOf(String myUid) {
    for (final m in members) {
      if (m != myUid) return m;
    }
    return null;
  }
}
