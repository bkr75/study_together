// PURE Dart: no Firebase. Study hall (Phase 12.3): [hallSize] students study
// in ONE session, each with their own lamp. The queue works like the pairing
// queue (one Firebase transaction on one node), but the node holds a small
// list of waiting students instead of one slot; the student who makes the
// list full starts the session for everybody.

/// How many students sit in one hall. The rules (database.rules.json, node
/// "hall") allow at most hallSize - 1 waiting, so change both together.
const hallSize = 3;

/// A waiting entry older than this is left over from a closed app.
const hallStaleMs = 120000;

enum HallAction { wait, start, alreadyWaiting }

class HallDecision {
  final HallAction action;

  /// The fresh students waiting before me (uid -> joinedAt). Written back
  /// together with me when the action is [HallAction.wait].
  final Map<String, Object> others;

  /// Everyone in the new session, me last. Only for [HallAction.start].
  final List<String> members;
  const HallDecision(this.action, this.others, this.members);
}

/// Decides what to do given the content of hall/{presetId}:
/// `{members: {uid: joinedAt, ...}}` or null when nobody waits.
/// - I am already in the list (a second tap): alreadyWaiting.
/// - I would be the [size]th student: start.
/// - otherwise: wait.
HallDecision decideHall({
  required Map? slot,
  required String myUid,
  required int nowMs,
  int size = hallSize,
  int staleAfterMs = hallStaleMs,
}) {
  final raw = slot?['members'];
  final others = <String, Object>{};
  var already = false;
  if (raw is Map) {
    for (final e in raw.entries) {
      final uid = e.key;
      final at = e.value;
      if (uid is! String || (at is! num && at is! Map)) continue;
      // A number older than the limit is stale; a pending server timestamp
      // (not a number yet) is obviously fresh.
      if (at is num && nowMs - at > staleAfterMs) continue;
      if (uid == myUid) {
        already = true;
      } else {
        others[uid] = at;
      }
    }
  }
  if (already) return HallDecision(HallAction.alreadyWaiting, others, const []);
  if (others.length + 1 >= size) {
    return HallDecision(
        HallAction.start, others, [...others.keys, myUid]);
  }
  return HallDecision(HallAction.wait, others, const []);
}

/// How many students are waiting (fresh entries) in what [hall/{presetId}]
/// holds, for "2 of 3 are here".
int hallWaitingCount(Map? slot, int nowMs) {
  final raw = slot?['members'];
  if (raw is! Map) return 0;
  var n = 0;
  for (final v in raw.values) {
    if (v is num && nowMs - v > hallStaleMs) continue;
    if (v is num || v is Map) n++;
  }
  return n;
}

/// Everyone else has left (their lamp is out): the hall is empty for me.
bool hallEmptyForMe(
    List<String> members, Map<String, String> states, String myUid) {
  final others = members.where((m) => m != myUid);
  return others.isNotEmpty && others.every((m) => states[m] == 'ended');
}

/// How many others still have their lamp lit (not 'ended').
int hallOthersHere(
        List<String> members, Map<String, String> states, String myUid) =>
    members.where((m) => m != myUid && states[m] != 'ended').length;

/// The name under a lamp: the nickname if there is one, else "Student 2".
/// The number is the place in the alphabetical order of the uids, so every
/// phone numbers the same student the same way.
String hallLabel(
    List<String> members, Map<String, String> names, String uid) {
  final n = names[uid];
  if (n != null) return n;
  final sorted = [...members]..sort();
  return 'Student ${sorted.indexOf(uid) + 1}';
}
