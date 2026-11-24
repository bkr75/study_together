import 'package:firebase_database/firebase_database.dart';
import '../models/preset.dart';
import 'database_provider.dart';
import 'pairing_logic.dart';

DatabaseReference _slot(Preset p) => database.ref('queue/${p.id}/waiting');

/// Joins the queue, or pairs with the user already waiting (section 6).
Future<void> findPartner(Preset preset, String myUid) async {
  var action = PairingAction.wait;
  String? otherUid;

  final result = await _slot(preset).runTransaction((Object? value) {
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
      'sessions/$sessionId': {
        'members': {myUid: true, other: true},
        'focusMin': preset.focusMin,
        'breakMin': preset.breakMin,
        'cycles': preset.cycles,
        'startedAt': ServerValue.timestamp,
        'status': 'active',
        'endedBy': null,
        'states': {myUid: 'studying', other: 'studying'},
      },
      'matches/$other': sessionId,
      'matches/$myUid': sessionId,
    });
  } else {
    // I am waiting: if I close the app, free the slot.
    await _slot(preset).onDisconnect().remove();
  }
}

/// Emits the session id when a match is written for me (null = no match yet).
Stream<String?> watchMatch(String myUid) => database
    .ref('matches/$myUid')
    .onValue
    .map((event) => event.snapshot.value as String?);

/// Removes my waiting slot only if it still holds my uid, and clears my match.
Future<void> cancelWaiting(Preset preset, String myUid) async {
  await _slot(preset).runTransaction((Object? value) {
    // null must also "succeed": aborting on a possibly stale local null would
    // skip the server check and leave a real slot behind.
    if (value == null || (value is Map && value['uid'] == myUid)) {
      return Transaction.success(null);
    }
    return Transaction.abort(); // someone else's slot, leave it
  });
  await clearMatch(preset, myUid);
}

/// Called once a match is handled: no pending disconnect-removal may survive,
/// or it could later delete someone else's waiting slot.
Future<void> clearMatch(Preset preset, String myUid) async {
  await _slot(preset).onDisconnect().cancel();
  await database.ref('matches/$myUid').remove();
}
