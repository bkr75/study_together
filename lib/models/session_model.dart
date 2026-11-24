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

  SessionModel({
    required this.members,
    required this.focusMin,
    required this.breakMin,
    required this.cycles,
    required this.startedAt,
    required this.status,
    required this.endedBy,
    required this.states,
    required this.streaks,
  });

  factory SessionModel.fromMap(Map data) {
    final started = data['startedAt'];
    return SessionModel(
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
    );
  }

  /// The other member's uid (null if not found).
  String? partnerOf(String myUid) {
    for (final m in members) {
      if (m != myUid) return m;
    }
    return null;
  }
}
