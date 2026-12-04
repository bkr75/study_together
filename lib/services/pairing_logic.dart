// PURE Dart: no Firebase imports, so it is easy to unit test.

enum PairingAction { wait, match, overwriteStale, alreadyWaiting }

/// Decides what to do given the current content of the waiting slot.
/// [slot] is `{uid, joinedAt}` or null/empty when nobody is waiting.
PairingAction decide({
  required Map? slot,
  required String myUid,
  required int nowMs,
  int staleAfterMs = 120000,
}) {
  if (slot == null || slot.isEmpty) return PairingAction.wait;
  if (slot['uid'] == myUid) return PairingAction.alreadyWaiting;

  // joinedAt is not an int while the server timestamp is still pending locally;
  // a just-written entry is obviously fresh, so only real numbers can be stale.
  final joinedAt = slot['joinedAt'];
  if (joinedAt is int && nowMs - joinedAt > staleAfterMs) {
    return PairingAction.overwriteStale; // strictly older than the limit
  }
  return PairingAction.match;
}

// ---- Smart matching by "Working on" (Phase 11.2) ---------------------------
// A student who says what they are working on first waits in a queue of the
// same session length AND the same kind of work; after [subjectWait] the
// search widens to the normal queue of that length. Same transaction and
// [decide] as before: only the queue key changes.

/// How long to look for someone doing the same kind of work.
const subjectWait = Duration(seconds: 30);

/// The queue key: "25-5_code" for coders on 25/5, or the plain preset id
/// ("25-5") when no kind of work was chosen. "other" says nothing about the
/// work, so it uses the plain queue too. Only letters, digits, "-" and "_",
/// so it is a valid Firebase key.
String queueIdFor(String presetId, String? intent) =>
    intent == null || intent == 'other' ? presetId : '${presetId}_$intent';

/// True when the student has waited in the same-work queue long enough and
/// should move to the queue for everyone on that length.
bool shouldWiden({
  required String queueId,
  required String presetId,
  required Duration waited,
}) =>
    queueId != presetId && waited >= subjectWait;
