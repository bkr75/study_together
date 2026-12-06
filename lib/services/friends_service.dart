import 'dart:async';
import 'dart:math';
import 'package:firebase_database/firebase_database.dart';
import '../models/history_entry.dart';
import '../models/preset.dart';
import '../models/public_profile.dart';
import 'database_provider.dart';
import 'friends_logic.dart';
import 'pact_logic.dart';
import 'pairing_service.dart';

// Friends page (Phase 11). Data model in CLAUDE.md section 5, rules in
// database.rules.json. Only account users (email) use it: the rules check
// auth.token.email for every social write.

// ---- My public profile -----------------------------------------------------

/// What I last wrote, so an unchanged history does not write again.
Map<String, Object?>? _lastPublished;
String? _lastPublishedUid;
String? _deletedUid; // set by deleteSocialData


/// Creates my friend code once (codes/{code} -> {uid, name}). A code that
/// already belongs to someone else is refused by the rules, so try another.
Future<String> _createCode(String uid, String name) async {
  final random = Random.secure();
  for (var i = 0; i < 6; i++) {
    final code = makeFriendCode(random);
    try {
      await database.ref('codes/$code').set({'uid': uid, 'name': name});
      return code;
    } catch (_) {
      // taken (permission denied): pick another
    }
  }
  throw StateError('Could not create a friend code. Try again.');
}

Future<void> _queue = Future.value();

/// Publishes my public summary (never the history itself) to profiles/{uid}.
/// Called when my history or nickname changes and when the app opens.
/// Calls run one after another, so two quick ones never make two codes.
Future<void> publishProfile({
  required String uid,
  required String name,
  required int sinceMs,
  required List<HistoryEntry> history,
}) =>
    _queue = _queue.catchError((Object _) {}).then((_) => _publish(
        uid: uid, name: name, sinceMs: sinceMs, history: history));

Future<void> _publish({
  required String uid,
  required String name,
  required int sinceMs,
  required List<HistoryEntry> history,
}) async {
  // "Delete my data" removes the history, which makes the tabs publish
  // again; a deleted account must never get its profile and code back.
  if (uid == _deletedUid) return;
  if (_lastPublishedUid != uid) {
    _lastPublished = null;
    _lastPublishedUid = uid;
  }
  final ref = database.ref('profiles/$uid');
  var old = _lastPublished;
  if (old == null) {
    final snap = await ref.get();
    old = snap.value is Map ? Map<String, Object?>.from(snap.value as Map) : {};
  }
  var code = old['code'] is String ? old['code'] as String : '';
  if (code.isEmpty) code = await _createCode(uid, name);
  final next = <String, Object?>{
    'name': name,
    'code': code,
    'public': old['public'] == true,
    'since': sinceMs,
    ...publicStats(history, DateTime.now()),
  };
  if (_same(old, next)) return;
  await ref.update(next);
  if (old['name'] != name && old['code'] == code) {
    await database.ref('codes/$code/name').set(name); // code lookups show it
  }
  _lastPublished = next;
}

bool _same(Map<String, Object?> a, Map<String, Object?> b) {
  for (final e in b.entries) {
    final x = a[e.key], y = e.value;
    if (y is List) {
      if (x is! List || x.length != y.length) return false;
      for (var i = 0; i < y.length; i++) {
        if (x[i] != y[i]) return false;
      }
    } else if (x != y) {
      return false;
    }
  }
  return true;
}

/// "Show me in Everyone": the flag on my profile and my directory entry
/// change together (one multi-path update).
Future<void> setPublic(String uid, bool on) async {
  await database.ref().update({
    'profiles/$uid/public': on,
    'directory/$uid': on ? true : null,
  });
  _lastPublished?['public'] = on;
}

/// A student's profile, live. null = deleted. A profile I may not read (not
/// public, not a friend) ends the stream with a permission error.
Stream<PublicProfile?> watchProfile(String uid) => database
    .ref('profiles/$uid')
    .onValue
    .map((e) => e.snapshot.value is Map
        ? PublicProfile.fromMap(uid, e.snapshot.value as Map)
        : null);

/// Several profiles at once (friends list, Everyone), live. Unreadable or
/// missing ones are left out.
Stream<Map<String, PublicProfile>> watchProfiles(Set<String> uids) {
  if (uids.isEmpty) return Stream.value(const {});
  final controller = StreamController<Map<String, PublicProfile>>();
  final found = <String, PublicProfile>{};
  final subs = <StreamSubscription<PublicProfile?>>[];
  controller.onListen = () {
    for (final uid in uids) {
      subs.add(watchProfile(uid).listen((p) {
        p == null ? found.remove(uid) : found[uid] = p;
        controller.add(Map.of(found));
      }, onError: (Object _) {
        // Not readable: leave this student out, but still answer, so the
        // list never waits forever for them.
        found.remove(uid);
        controller.add(Map.of(found));
      }));
    }
  };
  controller.onCancel = () async {
    for (final s in subs) {
      await s.cancel();
    }
  };
  return controller.stream;
}

// ---- Presence ------------------------------------------------------------------

/// online/{uid}: the app is open. The server removes it when the app closes
/// or loses its connection (onDisconnect); every time the connection comes
/// back (.info/connected), it is written again. Cancel the subscription to
/// stop.
StreamSubscription<DatabaseEvent> stayOnline(String uid) {
  final ref = database.ref('online/$uid');
  return database.ref('.info/connected').onValue.listen((e) async {
    if (e.snapshot.value != true) return;
    try {
      await ref.onDisconnect().remove();
      await ref.set(ServerValue.timestamp);
    } catch (_) {} // e.g. signed out meanwhile: nothing to show
  });
}

Future<void> goOffline(String uid) async {
  final ref = database.ref('online/$uid');
  await ref.remove();
  await ref.onDisconnect().cancel();
}

Stream<Map<Object?, Object?>?> watchOnline() => database
    .ref('online')
    .onValue
    .map((e) => e.snapshot.value as Map<Object?, Object?>?);

// ---- Codes, requests, friends --------------------------------------------------

/// Who owns this code: (uid, name), or null if nobody.
Future<({String uid, String name})?> lookupCode(String code) async {
  final v = (await database.ref('codes/$code').get()).value;
  if (v is! Map || v['uid'] is! String) return null;
  return (uid: v['uid'] as String, name: (v['name'] as String?) ?? '');
}

Stream<Set<String>> watchFriendIds(String me) => database
    .ref('friends/$me')
    .onValue
    .map((e) => {for (final c in e.snapshot.children) c.key!});

Stream<Set<String>> watchDirectory() => database
    .ref('directory')
    .onValue
    .map((e) => {for (final c in e.snapshot.children) c.key!});

class FriendRequest {
  final String fromUid;
  final String name;
  final int at;
  const FriendRequest(this.fromUid, this.name, this.at);
}

/// Requests sent to me, newest first.
Stream<List<FriendRequest>> watchRequests(String me) =>
    database.ref('friendRequests/$me').onValue.map((e) {
      final list = [
        for (final c in e.snapshot.children)
          if (c.value is Map)
            FriendRequest(c.key!, ((c.value as Map)['name'] as String?) ?? '',
                ((c.value as Map)['at'] as num?)?.toInt() ?? 0),
      ];
      list.sort((a, b) => b.at.compareTo(a.at));
      return list;
    });

Future<void> sendRequest(String me, String myName, String to) => database
    .ref('friendRequests/$to/$me')
    .set({'name': myName, 'at': ServerValue.timestamp});

/// Accept: both friend entries appear and the request (in both directions,
/// if they had also asked me) goes, in ONE update. The rules allow the
/// friend entries only while the request exists.
Future<void> acceptRequest(String me, String from) => database.ref().update({
      'friends/$me/$from': true,
      'friends/$from/$me': true,
      'friendRequests/$me/$from': null,
      'friendRequests/$from/$me': null,
    });

Future<void> declineRequest(String me, String from) =>
    database.ref('friendRequests/$me/$from').remove();

Future<void> removeFriend(String me, String other) => database.ref().update({
      'friends/$me/$other': null,
      'friends/$other/$me': null,
      'pacts/${pactId(me, other)}': null, // a pact needs a friendship
    });

// ---- Weekly pact (Phase 12.2) ---------------------------------------------------

/// The pact between me and a friend, live (null = none).
Stream<Pact?> watchPact(String me, String friend) =>
    database.ref('pacts/${pactId(me, friend)}').onValue.map((e) {
      final v = e.snapshot.value;
      if (v is! Map || !validPactGoal(v['goal'])) return null;
      return Pact(v['goal'] as int, (v['by'] as String?) ?? '');
    });

/// Sets or changes the weekly goal (either friend may).
Future<void> setPact(String me, String friend, int goal) =>
    database.ref('pacts/${pactId(me, friend)}').set(
        {'goal': goal, 'by': me, 'at': ServerValue.timestamp});

Future<void> clearPact(String me, String friend) =>
    database.ref('pacts/${pactId(me, friend)}').remove();

// ---- Invites -------------------------------------------------------------------

class Invite {
  final String fromUid;
  final String name;
  final Preset preset;
  final int at;
  const Invite(this.fromUid, this.name, this.preset, this.at);
}

/// Invites sent to me (expired ones are filtered by the screen with
/// inviteLive, because "now" moves on).
Stream<List<Invite>> watchInvites(String me) =>
    database.ref('invites/$me').onValue.map((e) => [
          for (final c in e.snapshot.children)
            if (c.value is Map)
              Invite(
                c.key!,
                ((c.value as Map)['name'] as String?) ?? '',
                Preset.custom(
                  ((c.value as Map)['focusMin'] as num?)?.toInt() ?? 25,
                  ((c.value as Map)['breakMin'] as num?)?.toInt() ?? 5,
                  ((c.value as Map)['cycles'] as num?)?.toInt() ?? 1,
                ),
                ((c.value as Map)['at'] as num?)?.toInt() ?? 0,
              ),
        ]);

/// I invite a friend. My old match pointer is cleared first, so only the
/// session my friend creates can open. If my app closes, the invite goes.
Future<void> sendInvite(String me, String myName, String to, Preset p) async {
  await database.ref('matches/$me').remove();
  final ref = database.ref('invites/$to/$me');
  await ref.onDisconnect().remove();
  await ref.set({
    'name': myName,
    'focusMin': p.focusMin,
    'breakMin': p.breakMin,
    'cycles': p.cycles,
    'at': ServerValue.timestamp,
  });
}

/// My invite to [to], live (null = gone: accepted, declined or cancelled).
Stream<Object?> watchMyInvite(String me, String to) =>
    database.ref('invites/$to/$me').onValue.map((e) => e.snapshot.value);

/// Removes the invite in a transaction and says whether it was still there.
/// The sender (cancel) and the friend (accept) both use this on the same
/// node, so exactly one of them wins: an invite is never both cancelled
/// and accepted.
Future<bool> _takeInvite(String to, String from) async {
  var had = false;
  final result =
      await database.ref('invites/$to/$from').runTransaction((Object? v) {
    // null must also "succeed": aborting on a possibly stale local null
    // would skip the server check (same reason as cancelWaiting).
    had = v != null;
    return Transaction.success(null);
  });
  return result.committed && had;
}

/// Sender cancels (or the 2 minutes are up). false = too late, the friend
/// already accepted or declined it.
Future<bool> cancelInvite(String me, String to) async {
  final cancelled = await _takeInvite(to, me);
  await database.ref('invites/$to/$me').onDisconnect().cancel();
  return cancelled;
}

/// I accept a friend's invite: the session is created by my phone and the
/// sender's match pointer opens it on theirs. Returns the session id, or
/// null if the invite was no longer there.
Future<String?> acceptInvite(String me, Invite invite) async {
  if (!await _takeInvite(me, invite.fromUid)) return null;
  final sessionId = database.ref('sessions').push().key!;
  await database.ref().update({
    'sessions/$sessionId': newSessionData(invite.preset, invite.fromUid, me),
    'matches/${invite.fromUid}': sessionId,
  });
  return sessionId;
}

/// The sender handled the match: clear the pointer, so a later waiting
/// screen never opens this session again.
Future<void> clearInviteMatch(String me) => database.ref('matches/$me').remove();

Future<void> declineInvite(String me, String from) =>
    database.ref('invites/$me/$from').remove();

// ---- Delete my data --------------------------------------------------------------

/// Removes everything social of mine: profile, code, Everyone entry,
/// presence, friends (both sides), requests and invites sent to me. Each
/// path is deleted on its own, because the rules grant deletes per child.
Future<void> deleteSocialData(String uid) async {
  _deletedUid = uid; // no more publishing for this account...
  await _queue.catchError((Object _) {}); // ...and none still running
  final profile = (await database.ref('profiles/$uid').get()).value;
  final code = profile is Map ? profile['code'] : null;
  final friends = (await database.ref('friends/$uid').get()).children;
  final requests = (await database.ref('friendRequests/$uid').get()).children;
  final invites = (await database.ref('invites/$uid').get()).children;
  await database.ref().update({
    'profiles/$uid': null,
    if (code is String && code.isNotEmpty) 'codes/$code': null,
    'directory/$uid': null,
    'online/$uid': null,
    for (final f in friends) ...{
      'friends/$uid/${f.key}': null,
      'friends/${f.key}/$uid': null,
      'pacts/${pactId(uid, f.key!)}': null,
    },
    for (final r in requests) 'friendRequests/$uid/${r.key}': null,
    for (final i in invites) 'invites/$uid/${i.key}': null,
  });
  _lastPublished = null;
}
