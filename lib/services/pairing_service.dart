import 'package:firebase_database/firebase_database.dart';
import '../models/preset.dart';
import 'database_provider.dart';
import 'pairing_logic.dart';

/// The waiting slot of a queue: the preset's own, or a same-work queue
/// (smart matching, [queueId] from queueIdFor).
DatabaseReference _slot(Preset p, [String? queueId]) =>
    database.ref('queue/${queueId ?? p.id}/waiting');

/// A new session for two members (section 5). Also used when a friend
/// accepts an invite (friends_service.dart), so both start the same way.
Map<String, Object?> newSessionData(Preset preset, String a, String b) => {
      'members': {a: true, b: true},
      'focusMin': preset.focusMin,
      'breakMin': preset.breakMin,
      'cycles': preset.cycles,
      'startedAt': ServerValue.timestamp,
      'status': 'active',
      'endedBy': null,
      'states': {a: 'studying', b: 'studying'},
    };

/// Joins the queue, or pairs with the user already waiting (section 6).
/// [queueId]: the same-work queue of smart matching (default: the preset).
Future<void> findPartner(Preset preset, String myUid, {String? queueId}) async {
  var action = PairingAction.wait;
  String? otherUid;

  final result = await _slot(preset, queueId).runTransaction((Object? value) {
    // The handler may run several times (Firebase retries on conflict);
    // the values from the last run are the ones that get committed.
    final slot = value is Map ? value : null;
    action = decide(
      slot: slot,
      myUid: myUid,
      nowMs: DateTime.now().millisecondsSinceEpoch,
    );
    switch (action) {
      case PairingAction.wait:
      case PairingAction.overwriteStale:
        return Transaction.success({
          'uid': myUid,
          'joinedAt': ServerValue.timestamp,
        });
      case PairingAction.match:
        otherUid = slot!['uid'] as String;
        return Transaction.success(null); // I took the slot
      case PairingAction.alreadyWaiting:
        return Transaction.abort();
    }
  });

  if (!result.committed) return; // alreadyWaiting: nothing to do

  if (action == PairingAction.match) {
    final other = otherUid!;
    // One atomic update: the session and both match pointers appear together.
    final sessionId = database.ref('sessions').push().key!;
    await database.ref().update({
      'sessions/$sessionId': newSessionData(preset, myUid, other),
      'matches/$other': sessionId,
      'matches/$myUid': sessionId,
    });
  } else {
    // I am waiting: if I close the app, free the slot.
    await _slot(preset, queueId).onDisconnect().remove();
  }
}

/// Keeps my waiting slot fresh. A slot older than 2 minutes counts as stale
/// (pairing_logic.decide), so a student who waits longer would be overwritten
/// by the next student and never matched. Called every 30 s while waiting. The
/// rules refuse the write when the slot is not mine or is gone, so a late call
/// is harmless (the error is ignored by the caller).
Future<void> refreshWaiting(Preset preset, {String? queueId}) =>
    _slot(preset, queueId).child('joinedAt').set(ServerValue.timestamp);

/// True while this phone is connected to the database. When the connection
/// drops, the server runs my onDisconnect handlers: a waiting seat is removed.
/// The waiting screens use this to sit down again after the connection is back
/// (otherwise they would say "waiting" for a seat that no longer exists).
Stream<bool> watchConnected() => database
    .ref('.info/connected')
    .onValue
    .map((event) => event.snapshot.value == true);

/// Clears a match pointer left over from an earlier search, BEFORE a new
/// search starts. Without it, the waiting screen would open that old session
/// at once. (It can be left over when the app was closed after a partner
/// matched me but before I opened the session.) Invites and the study hall do
/// the same first step. Nobody can have matched me yet, because my slot does
/// not exist until findPartner runs.
Future<void> clearOldMatch(String myUid) =>
    database.ref('matches/$myUid').remove();

/// Emits the session id when a match is written for me (null = no match yet).
Stream<String?> watchMatch(String myUid) => database
    .ref('matches/$myUid')
    .onValue
    .map((event) => event.snapshot.value as String?);

/// Removes my waiting slot only if it still holds my uid, and clears my match.
Future<void> cancelWaiting(Preset preset, String myUid, {String? queueId}) async {
  await _slot(preset, queueId).runTransaction((Object? value) {
    // null must also "succeed": aborting on a possibly stale local null would
    // skip the server check and leave a real slot behind.
    if (value == null || (value is Map && value['uid'] == myUid)) {
      return Transaction.success(null);
    }
    return Transaction.abort(); // someone else's slot, leave it
  });
  await clearMatch(preset, myUid, queueId: queueId);
}

/// Smart matching: leave the same-work queue to widen the search. Returns
/// true if my slot was still there (nobody took me), false if it was gone:
/// then someone probably matched me a moment ago and a match will arrive.
/// The match pointer is NOT cleared here, so that match is not lost.
Future<bool> leaveQueue(Preset preset, String myUid, String queueId) async {
  var held = false;
  await _slot(preset, queueId).runTransaction((Object? value) {
    held = value is Map && value['uid'] == myUid; // the last run counts
    if (value == null || held) return Transaction.success(null);
    return Transaction.abort(); // someone else's slot, leave it
  });
  await _slot(preset, queueId).onDisconnect().cancel();
  return held;
}

/// Called once a match is handled: no pending disconnect-removal may survive,
/// or it could later delete someone else's waiting slot.
Future<void> clearMatch(Preset preset, String myUid, {String? queueId}) async {
  await _slot(preset, queueId).onDisconnect().cancel();
  await database.ref('matches/$myUid').remove();
}
