import 'preset.dart';

/// One row of users/{uid}/history/{sessionId}. Plain Dart, no Firebase.
class HistoryEntry {
  final String sessionId;
  final DateTime startedAt; // local time
  final int focusMin;
  final int breakMin;
  final int cycles;
  final bool completed; // false = ended early

  HistoryEntry({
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
      );
}
