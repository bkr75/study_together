import 'preset.dart';
import 'session_extras.dart';

/// One row of users/{uid}/history/{sessionId}. Plain Dart, no Firebase.
class HistoryEntry {
  final String sessionId;
  final DateTime startedAt; // local time
  final int focusMin;
  final int breakMin;
  final int cycles;
  final bool completed; // false = ended early
  final String? intent; // optional, see session_extras.dart
  final String? outcome; // optional, my own check-in
  final bool steady; // full session where nobody left: a twin star
  // Phase 11.1: the partner's anonymous uid, for the buddy streak with a
  // friend. Private like the rest of my history; older entries have none.
  final String? partner;

  HistoryEntry({
    this.steady = false,
    this.partner,
    this.intent,
    this.outcome,
    required this.sessionId,
    required this.startedAt,
    required this.focusMin,
    required this.breakMin,
    required this.cycles,
    required this.completed,
  });

  String get presetId => presetIdFor(focusMin, breakMin, cycles);

  factory HistoryEntry.fromMap(String sessionId, Map data) => HistoryEntry(
        sessionId: sessionId,
        startedAt: DateTime.fromMillisecondsSinceEpoch(data['startedAt'] as int),
        focusMin: data['focusMin'] as int,
        breakMin: data['breakMin'] as int,
        cycles: data['cycles'] as int,
        completed: data['completed'] as bool,
        // Older entries have neither; a bad value is ignored, not a crash.
        intent: isIntent(data['intent']) ? data['intent'] as String : null,
        outcome: isOutcome(data['outcome']) ? data['outcome'] as String : null,
        steady: data['steady'] == true,
        partner: data['partner'] is String ? data['partner'] as String : null,
      );
}
