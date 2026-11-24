import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/services/pairing_logic.dart';

void main() {
  const now = 1000000;

  test('P1: empty slot -> wait', () {
    expect(decide(slot: null, myUid: 'me', nowMs: now), PairingAction.wait);
    expect(decide(slot: {}, myUid: 'me', nowMs: now), PairingAction.wait);
  });

  test('P2: own uid in slot -> alreadyWaiting', () {
    final slot = {'uid': 'me', 'joinedAt': now - 1000};
    expect(decide(slot: slot, myUid: 'me', nowMs: now),
        PairingAction.alreadyWaiting);
  });

  test('P3: stale slot from another user -> overwriteStale', () {
    final slot = {'uid': 'other', 'joinedAt': now - 120001};
    expect(decide(slot: slot, myUid: 'me', nowMs: now),
        PairingAction.overwriteStale);
  });

  test('P4: fresh slot from another user -> match', () {
    final slot = {'uid': 'other', 'joinedAt': now - 5000};
    expect(decide(slot: slot, myUid: 'me', nowMs: now), PairingAction.match);
  });

  test('P5: exactly at the threshold is not stale -> match', () {
    final slot = {'uid': 'other', 'joinedAt': now - 120000};
    expect(decide(slot: slot, myUid: 'me', nowMs: now), PairingAction.match);
  });
}
