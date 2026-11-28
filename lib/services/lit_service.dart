import 'package:firebase_database/firebase_database.dart';
import 'database_provider.dart';

// "Lamps lit now" (DESIGN.md 25). lit/{uid} = the server time my lamp was lit
// in a session. Only I can write my entry (database.rules.json); everyone
// signed in can read the node, but it holds only anonymous ids and times,
// and Home shows nothing but the count.

/// My lamp is lit: I am in a study session. If the app is closed or loses
/// its connection, the server removes the entry by itself (onDisconnect).
Future<void> markLit(String uid) async {
  final ref = database.ref('lit/$uid');
  await ref.onDisconnect().remove();
  await ref.set(ServerValue.timestamp);
}

/// I left the session: my lamp is no longer counted.
Future<void> clearLit(String uid) async {
  final ref = database.ref('lit/$uid');
  await ref.remove();
  await ref.onDisconnect().cancel();
}

/// The whole `lit` node, live (null when nobody is studying).
Stream<Map<Object?, Object?>?> watchLit() => database
    .ref('lit')
    .onValue
    .map((e) => e.snapshot.value as Map<Object?, Object?>?);
