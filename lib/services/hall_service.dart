import 'package:firebase_database/firebase_database.dart';
import '../models/preset.dart';
import 'database_provider.dart';
import 'hall_logic.dart';

// Study hall (Phase 12.3). hall/{presetId}/members/{uid} = joinedAt: the
// students waiting for a hall of this length. Joining is ONE transaction on
// hall/{presetId}, like the pairing queue, so two students tapping at the
// same moment can never both become "the third".

DatabaseReference _node(Preset p) => database.ref('hall/${p.id}');

/// A new hall session: the same shape as a two-person session (section 5),
/// for any number of members, plus `hall: true`.
Map<String, Object?> newHallSessionData(Preset preset, List<String> uids) => {
      'members': {for (final u in uids) u: true},
      'focusMin': preset.focusMin,
      'breakMin': preset.breakMin,
      'cycles': preset.cycles,
      'startedAt': ServerValue.timestamp,
      'status': 'active',
      'endedBy': null,
      'states': {for (final u in uids) u: 'studying'},
      'hall': true,
    };

/// Joins the hall queue, or fills the hall and starts the session.
Future<void> joinHall(Preset preset, String myUid) async {
  // An old pointer must never open an old session.
  await database.ref('matches/$myUid').remove();
  var decision = decideHall(slot: null, myUid: myUid, nowMs: 0);

  final result = await _node(preset).runTransaction((Object? value) {
    // May run several times (Firebase retries on conflict); the last run counts.
    decision = decideHall(
      slot: value is Map ? value : null,
      myUid: myUid,
      nowMs: DateTime.now().millisecondsSinceEpoch,
    );
    switch (decision.action) {
      case HallAction.wait:
        return Transaction.success({
          'members': {
            ...decision.others,
            myUid: ServerValue.timestamp,
          },
        });
      case HallAction.start:
        return Transaction.success(null); // the hall is full: the queue is empty
      case HallAction.alreadyWaiting:
        return Transaction.abort();
    }
  });
  if (!result.committed) return;

  if (decision.action == HallAction.start) {
    // One atomic update: the session and every match pointer appear together.
    final sessionId = database.ref('sessions').push().key!;
    await database.ref().update({
      'sessions/$sessionId': newHallSessionData(preset, decision.members),
      for (final m in decision.members) 'matches/$m': sessionId,
    });
  } else {
    // Closing the app while waiting frees my seat.
    await _node(preset).child('members/$myUid').onDisconnect().remove();
  }
}

/// Leaves the queue (only my seat) and clears my match pointer.
Future<void> cancelHall(Preset preset, String myUid) async {
  await _node(preset).child('members/$myUid').remove();
  await clearHallMatch(preset, myUid);
}

/// A match was handled: no pending disconnect-removal may survive, or it
/// could later empty a seat I no longer hold.
Future<void> clearHallMatch(Preset preset, String myUid) async {
  await _node(preset).child('members/$myUid').onDisconnect().cancel();
  await database.ref('matches/$myUid').remove();
}

/// The waiting list of this length, live (for "2 of 3 are here").
Stream<Map?> watchHall(Preset preset) => _node(preset)
    .onValue
    .map((e) => e.snapshot.value is Map ? e.snapshot.value as Map : null);

/// I leave a running hall: my lamp goes out, the others carry on. The
/// session itself is NOT ended (unlike a two-person session).
Future<void> leaveHall(String sessionId, String uid) =>
    database.ref('sessions/$sessionId/states/$uid').set('ended');
