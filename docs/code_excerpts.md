# Code excerpts for Chapter 4.6 (sample code of the main features)

Copied from the real source on 3 Dec 2026, with line numbers so you can screenshot the same lines in your editor (the lecturer's Appendix F also asks for code screenshots). **The explanation paragraph under each excerpt is yours to write**; the "Points to explain" lines only remind you what the examiners may ask about. If the code changes, re-copy it.

---

## 1. Pairing decision (pure logic) — FR: pairing queue

`lib/services/pairing_logic.dart` lines 3-23. Tested in `test/pairing_logic_test.dart`.

```dart
enum PairingAction { wait, match, overwriteStale, alreadyWaiting }

PairingAction decide({
  required Map? slot,
  required String myUid,
  required int nowMs,
  int staleAfterMs = 120000,
}) {
  if (slot == null || slot.isEmpty) return PairingAction.wait;
  if (slot['uid'] == myUid) return PairingAction.alreadyWaiting;

  final joinedAt = slot['joinedAt'];
  if (joinedAt is int && nowMs - joinedAt > staleAfterMs) {
    return PairingAction.overwriteStale;
  }
  return PairingAction.match;
}
```

Points to explain: the four outcomes; why it has no Firebase import (unit testable); the 2-minute stale rule.

## 2. Pairing with a Realtime Database transaction — FR: pairing queue

`lib/services/pairing_service.dart` lines 9-61.

```dart
Future<void> findPartner(Preset preset, String myUid) async {
  var action = PairingAction.wait;
  String? otherUid;

  final result = await _slot(preset).runTransaction((Object? value) {
    final slot = value is Map ? value : null;
    action = decide(slot: slot, myUid: myUid,
        nowMs: DateTime.now().millisecondsSinceEpoch);
    switch (action) {
      case PairingAction.wait:
      case PairingAction.overwriteStale:
        return Transaction.success({'uid': myUid, 'joinedAt': ServerValue.timestamp});
      case PairingAction.match:
        otherUid = slot!['uid'] as String;
        return Transaction.success(null); // I took the slot
      case PairingAction.alreadyWaiting:
        return Transaction.abort();
    }
  });

  if (!result.committed) return;

  if (action == PairingAction.match) {
    final other = otherUid!;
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
    await _slot(preset).onDisconnect().remove();
  }
}
```

(Comments removed here to save space; they are in the source.)

Points to explain: why a transaction stops two users taking the same slot; why the handler can run more than once; the single multi-path `update` so the session and both matches appear together; `onDisconnect().remove()` when the waiting user closes the app.

## 3. Synchronized timer (derive, don't store) — FR: synchronized timer

`lib/services/timer_logic.dart` lines 6-35. Tested in `test/timer_logic_test.dart`.

```dart
enum Phase { focus, rest, finished }

Duration _clamp(Duration elapsed) =>
    elapsed.isNegative ? Duration.zero : elapsed;

Phase currentPhase(Duration elapsed, int focusMin, int breakMin, int cycles) {
  final e = _clamp(elapsed).inMilliseconds;
  final cycleMs = Duration(minutes: focusMin + breakMin).inMilliseconds;
  if (e >= cycleMs * cycles) return Phase.finished;
  final inCycle = e % cycleMs;
  return inCycle < Duration(minutes: focusMin).inMilliseconds
      ? Phase.focus
      : Phase.rest;
}

Duration remainingInPhase(
    Duration elapsed, int focusMin, int breakMin, int cycles) {
  final e = _clamp(elapsed).inMilliseconds;
  final focusMs = Duration(minutes: focusMin).inMilliseconds;
  final cycleMs = Duration(minutes: focusMin + breakMin).inMilliseconds;
  final inCycle = e % cycleMs;
  switch (currentPhase(elapsed, focusMin, breakMin, cycles)) {
    case Phase.focus:
      return Duration(milliseconds: focusMs - inCycle);
    case Phase.rest:
      return Duration(milliseconds: cycleMs - inCycle);
    case Phase.finished:
      return Duration.zero;
  }
}
```

And the server clock offset, `lib/services/session_service.dart` lines 12-16:

```dart
/// serverNow = DateTime.now() + offset
Stream<Duration> serverOffset() =>
    database.ref('.info/serverTimeOffset').onValue.map((e) =>
        Duration(milliseconds: ((e.snapshot.value as num?) ?? 0).toInt()));
```

Points to explain: only `startedAt` is stored, never the countdown; `elapsed = serverNow - startedAt`; the modulo (`%`) finds the position inside the current cycle; why both phones agree even if their clocks differ; the 1-second `Timer.periodic` only redraws the screen.

## 4. Partner status and disconnects — FR: real-time status, partner-left

`lib/services/session_service.dart` lines 18-22 and 41-46.

```dart
Future<void> markPresence(String sessionId, String uid) => database
    .ref('sessions/$sessionId/states/$uid')
    .onDisconnect()
    .set('ended');

Future<void> endSession(String sessionId, String uid) =>
    database.ref('sessions/$sessionId').update({
      'states/$uid': 'ended',
      'status': 'ended',
      'endedBy': uid,
    });
```

Points to explain: `onDisconnect` is stored on the server and runs even if the phone crashes; the partner's screen listens to `states` with a stream and shows "Your partner left".

## 5. Report partner — FR: report

`lib/services/report_service.dart` lines 6-21. Validation tested in `test/validators_test.dart`.

```dart
Future<void> submitReport(ReportModel r) async {
  final error = validateReport(
    reason: r.reason,
    reporterUid: r.reporterUid,
    reportedUid: r.reportedUid,
  );
  if (error != null) throw StateError(error);

  await database.ref('reports').push().set({
    'sessionId': r.sessionId,
    'reporterUid': r.reporterUid,
    'reportedUid': r.reportedUid,
    'reason': r.reason,
    'createdAt': ServerValue.timestamp,
  });
}
```

Points to explain: validation before writing (reason from a fixed list, cannot report yourself); reports are create-only and unreadable by normal users (rules).

## 6. Security rules — non-functional: security / privacy

`database.rules.json` lines 10-21 (queue) and 91-96 (states).

```json
"queue": {
  "$presetId": {
    "waiting": {
      ".read": "auth != null",
      ".write": "auth != null",
      ".validate": "!newData.exists() || (newData.hasChildren(['uid', 'joinedAt']) && newData.child('uid').val() === auth.uid)",
      "uid": { ".validate": "newData.isString()" },
      "joinedAt": { ".validate": "newData.isNumber()" },
      "$other": { ".validate": false }
    }
  }
},
```

```json
"states": {
  "$uid": {
    ".write": "auth != null && auth.uid === $uid",
    ".validate": "(newData.val() === 'studying' || newData.val() === 'break' || newData.val() === 'away' || newData.val() === 'ended') && newData.parent().parent().child('members').child($uid).exists()"
  }
},
```

Points to explain: a user can only put their own uid in the queue; each user can only write their own status, only from the fixed list, and only if they are a member of that session.

## 7. Accepting a friend request (Phase 11) — Friends page, security

`lib/services/friends_service.dart` lines 221-226 and `database.rules.json` lines 120-127 (copied 4 Dec 2026).

```dart
Future<void> acceptRequest(String me, String from) => database.ref().update({
      'friends/$me/$from': true,
      'friends/$from/$me': true,
      'friendRequests/$me/$from': null,
      'friendRequests/$from/$me': null,
    });
```

```json
"friends": {
  "$a": {
    ".read": "auth != null && auth.uid === $a",
    "$b": {
      ".write": "auth != null && ((newData.val() === true && ((auth.uid === $a && root.child('friendRequests').child($a).child($b).exists()) || (auth.uid === $b && root.child('friendRequests').child($b).child($a).exists()))) || (!newData.exists() && (auth.uid === $a || auth.uid === $b)))"
    }
  }
},
```

Points to explain: one multi-path `update`, so both friend entries appear and the request disappears together (never half a friendship); in the rule, `root` is the database BEFORE the update, so it still contains the request; nobody can make themselves someone's friend without a request from that person; either friend can remove it. Checked by R29-R31 and R46-R47 in `tool/rules_check.mjs`.

## 8. Accept vs cancel an invite: one transaction decides (Phase 11)

`lib/services/friends_service.dart` lines 283-318.

```dart
Future<bool> _takeInvite(String to, String from) async {
  var had = false;
  final result =
      await database.ref('invites/$to/$from').runTransaction((Object? v) {
    had = v != null;
    return Transaction.success(null);
  });
  return result.committed && had;
}

Future<bool> cancelInvite(String me, String to) async {
  final cancelled = await _takeInvite(to, me);
  await database.ref('invites/$to/$me').onDisconnect().cancel();
  return cancelled;
}

Future<String?> acceptInvite(String me, Invite invite) async {
  if (!await _takeInvite(me, invite.fromUid)) return null;
  final sessionId = database.ref('sessions').push().key!;
  await database.ref().update({
    'sessions/$sessionId': newSessionData(invite.preset, invite.fromUid, me),
    'matches/${invite.fromUid}': sessionId,
  });
  return sessionId;
}
```

(Comments removed here to save space; they are in the source.)

Points to explain: the race (the friend taps Accept in the same second the inviter cancels or the 2 minutes end); both sides remove the invite with a transaction on the SAME node, and only the one that still finds it there goes on; the accepted session is created exactly like a pairing session (`newSessionData`) and opened on the inviter's phone through the same `matches/{uid}` pointer as pairing, so no new session code was needed.

## 9. Smart matching: same work first, then everyone (Phase 11.2)

`lib/services/pairing_logic.dart` lines 32-48 (pure, tested by SM1-SM3), `lib/services/pairing_service.dart` lines 94-103, `lib/screens/waiting_screen.dart` lines 66-83.

```dart
const subjectWait = Duration(seconds: 30);

String queueIdFor(String presetId, String? intent) =>
    intent == null || intent == 'other' ? presetId : '${presetId}_$intent';

bool shouldWiden({
  required String queueId,
  required String presetId,
  required Duration waited,
}) =>
    queueId != presetId && waited >= subjectWait;
```

```dart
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
```

Points to explain: only the queue KEY changes ("25-5_code"), so the same transaction and `decide()` from excerpts 1-2 protect it; after 30 s the phone leaves that queue with a transaction and joins the normal one; if its slot is already gone, someone matched it a moment ago, so it waits 3 s for the match pointer before widening; the limit (two coders more than 30 s apart meet only after the second widens).

## 10. Buddy streak from my own history (Phase 11.1)

`lib/services/friends_logic.dart` lines 169-184 (pure, tested by BS1-BS3).

```dart
int buddyStreak(List<HistoryEntry> history, String partner, DateTime now) {
  final days = {
    for (final h in history)
      if (h.completed && h.partner == partner) dateKey(h.startedAt),
  };
  final l = now.toLocal();
  var d = DateTime(l.year, l.month, l.day);
  if (!days.contains(dateKey(d))) d = DateTime(d.year, d.month, d.day - 1);
  var n = 0;
  while (days.contains(dateKey(d))) {
    n++;
    d = DateTime(d.year, d.month, d.day - 1);
  }
  return n;
}
```

Points to explain: a Set of calendar days (no duplicates), counting back day by day; "today without a session yet" is not a break; days are built with `DateTime(y, m, d - 1)`, not by subtracting 24 hours, so daylight-saving changes cannot skip a day; computed only from MY history, so no private data of the friend is read.

## 11. Study hall: who starts the session (Phase 12.3)

`lib/services/hall_logic.dart` lines 33-65 (pure, tested by HL1-HL4).

```dart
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
    return HallDecision(HallAction.start, others, [...others.keys, myUid]);
  }
  return HallDecision(HallAction.wait, others, const []);
}
```

Points to explain: it is the pairing idea of excerpts 1-2 with a list instead of one slot; the function only decides, the Firebase transaction in `hall_service.dart` (`joinHall`) applies it, so two students tapping at the same moment cannot both become the third; a seat older than 2 minutes is ignored (closed app); the student who fills the last seat writes the session and the `matches` pointer for all three.

## 12. Weekly pact: progress from my own history (Phase 12.2)

`lib/services/pact_logic.dart` lines 33-39 (pure, tested by PA3).

```dart
int pactProgress(List<HistoryEntry> history, String friend, DateTime now) {
  final start = weekStart(now);
  return history
      .where((h) =>
          h.completed && h.partner == friend && !h.startedAt.isBefore(start))
      .length;
}
```

Points to explain: the database stores only the goal (1-7), never the progress; each phone counts the completed sessions with that friend since Monday 00:00 from its own private history, so nothing about the friend is read and the two phones show the same number because both histories hold the same sessions.

## Optional (if you have room)

- Focus insights: `lib/services/insights_logic.dart` (`focusInsights`), tested by IN1-IN6.
- Friend codes and the public summary: `lib/services/friends_logic.dart` (`makeFriendCode`, `normalizeFriendCode`, `publicStats`, `streakAsOf`), tested by FD1-FD12.

- Streak calculation: `lib/services/streak_logic.dart` (`longestStreak` lines 6-24, `liveStreak` from line 39).
- Quick messages limit: `lib/services/quick_logic.dart`.
