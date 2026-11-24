import '../models/session_model.dart';
import 'database_provider.dart';

/// Live updates of sessions/{id}. Skips the event where the node is missing.
Stream<SessionModel> watchSession(String sessionId) => database
    .ref('sessions/$sessionId')
    .onValue
    .where((e) => e.snapshot.value is Map)
    .map((e) => SessionModel.fromMap(e.snapshot.value as Map));

/// Difference between the server clock and this phone's clock.
/// serverNow = DateTime.now() + offset
Stream<Duration> serverOffset() =>
    database.ref('.info/serverTimeOffset').onValue.map((e) =>
        Duration(milliseconds: ((e.snapshot.value as num?) ?? 0).toInt()));

/// If the app crashes or the tab closes, the partner sees me as "ended".
Future<void> markPresence(String sessionId, String uid) => database
    .ref('sessions/$sessionId/states/$uid')
    .onDisconnect()
    .set('ended');

/// Shares my streak (just a number) with my partner. Only I can write my slot.
Future<void> setMyStreak(String sessionId, String uid, int streak) =>
    database.ref('sessions/$sessionId/streaks/$uid').set(streak);

Future<void> setMyState(String sessionId, String uid, String state) =>
    database.ref('sessions/$sessionId/states/$uid').set(state);

/// All cycles done. Both clients may write this; same value, so it is idempotent.
/// Deliberately does not touch anyone's state (that would look like "left").
Future<void> markCompleted(String sessionId) =>
    database.ref('sessions/$sessionId/status').set('completed');

Future<void> endSession(String sessionId, String uid) =>
    database.ref('sessions/$sessionId').update({
      'states/$uid': 'ended',
      'status': 'ended',
      'endedBy': uid,
    });
