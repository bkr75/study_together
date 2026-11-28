import 'package:firebase_database/firebase_database.dart';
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

/// Shares my nickname with my partner (account users only; guests write
/// nothing and are shown as "Anonymous student"). Never the email or uid.
Future<void> setMyName(String sessionId, String uid, String name) =>
    database.ref('sessions/$sessionId/names/$uid').set(name);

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

/// FR5: my opt-in flag. Only I can write my own slot (see the rules).
Future<void> setQuickEnabled(String sessionId, String uid, bool on) =>
    database.ref('sessions/$sessionId/quickEnabled/$uid').set(on);

/// DESIGN.md 16: what I am working on (a fixed id). The rules allow each of
/// these three to be written once, by me, from the fixed list only.
Future<void> setMyIntent(String sessionId, String uid, String intent) =>
    database.ref('sessions/$sessionId/intents/$uid').set(intent);

/// My check-in, also kept in my own history entry (update(), so the entry
/// written when the session ended is not replaced).
Future<void> setMyOutcome(String sessionId, String uid, String outcome) =>
    database.ref().update({
      'sessions/$sessionId/outcomes/$uid': outcome,
      'users/$uid/history/$sessionId/outcome': outcome,
    });

/// Shared flame (DESIGN.md 17): I left the app during focus. One atomic
/// write, so the partner never sees "away" without the time it began.
Future<void> setAway(String sessionId, String uid) =>
    database.ref('sessions/$sessionId').update({
      'states/$uid': 'away',
      'awaySince/$uid': ServerValue.timestamp,
    });

/// How many of my absences counted (longer than the grace period).
Future<void> setAwayCount(String sessionId, String uid, int count) =>
    database.ref('sessions/$sessionId/awayCount/$uid').set(count);

/// The thank-you I send my partner (stored under MY uid; they read it).
Future<void> sendKudos(String sessionId, String uid, String kudos) =>
    database.ref('sessions/$sessionId/kudos/$uid').set(kudos);

/// FR5: overwrites my one and only quick message (no history is kept).
Future<void> sendQuick(String sessionId, String uid, String code) => database
    .ref('sessions/$sessionId/quick/$uid')
    .set({'code': code, 'ts': ServerValue.timestamp});
