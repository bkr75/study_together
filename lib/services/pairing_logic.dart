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
