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

## Optional (if you have room)

- Streak calculation: `lib/services/streak_logic.dart` (`longestStreak` lines 6-24, `liveStreak` from line 39).
- Quick messages limit: `lib/services/quick_logic.dart`.
