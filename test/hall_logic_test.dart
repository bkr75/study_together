import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/models/session_model.dart';
import 'package:study_together/services/hall_logic.dart';

void main() {
  const now = 1000000;
  Map slot(Map<String, Object> members) => {'members': members};

  test('HL1: the first and second student wait', () {
    final first = decideHall(slot: null, myUid: 'a', nowMs: now);
    expect(first.action, HallAction.wait);
    expect(first.others, isEmpty);
    final second =
        decideHall(slot: slot({'a': now - 1000}), myUid: 'b', nowMs: now);
    expect(second.action, HallAction.wait);
    expect(second.others.keys, ['a']);
  });

  test('HL2: the third student starts the hall with everyone, me last', () {
    final d = decideHall(
        slot: slot({'a': now - 5000, 'b': now - 1000}), myUid: 'c', nowMs: now);
    expect(d.action, HallAction.start);
    expect(d.members, ['a', 'b', 'c']);
  });

  test('HL3: a second tap while waiting changes nothing', () {
    final d = decideHall(
        slot: slot({'a': now - 1000}), myUid: 'a', nowMs: now);
    expect(d.action, HallAction.alreadyWaiting);
  });

  test('HL4: a leftover seat older than 2 minutes is ignored, a fresh one is not', () {
    // a is stale (121 s), b is fresh: c only makes 2 of 3, so c waits.
    final d = decideHall(
        slot: slot({'a': now - 121000, 'b': now - 1000}),
        myUid: 'c',
        nowMs: now);
    expect(d.action, HallAction.wait);
    expect(d.others.keys, ['b']);
    // exactly 120 s is still fresh
    final edge = decideHall(
        slot: slot({'a': now - 120000, 'b': now - 1000}),
        myUid: 'c',
        nowMs: now);
    expect(edge.action, HallAction.start);
  });

  test('HL5: a stale seat of mine does not block me from joining again', () {
    final d =
        decideHall(slot: slot({'a': now - 200000}), myUid: 'a', nowMs: now);
    expect(d.action, HallAction.wait);
  });

  test('HL6: a pending server timestamp counts as fresh; junk is skipped', () {
    final d = decideHall(
        slot: slot({
          'a': {'.sv': 'timestamp'},
          'b': 'junk',
        }),
        myUid: 'c',
        nowMs: now);
    expect(d.action, HallAction.wait);
    expect(d.others.keys, ['a']);
    expect(decideHall(slot: {'members': 5}, myUid: 'c', nowMs: now).action,
        HallAction.wait);
  });

  test('HL7: waiting count ignores stale seats', () {
    expect(hallWaitingCount(null, now), 0);
    expect(
        hallWaitingCount(
            slot({'a': now - 1000, 'b': now - 500000, 'c': now}), now),
        2);
  });

  test('HL8: the hall is empty for me only when every other lamp is out', () {
    const m = ['a', 'b', 'c'];
    expect(hallEmptyForMe(m, {'a': 'studying', 'b': 'ended', 'c': 'ended'}, 'a'),
        true);
    expect(hallEmptyForMe(m, {'a': 'studying', 'b': 'studying', 'c': 'ended'}, 'a'),
        false);
    expect(hallEmptyForMe(['a'], {'a': 'studying'}, 'a'), false); // alone
    expect(hallOthersHere(m, {'a': 'studying', 'b': 'break', 'c': 'ended'}, 'a'),
        1);
  });

  test('HL9: names: nickname, else "Student N" the same on every phone', () {
    const m = ['zed', 'amy', 'bob'];
    expect(hallLabel(m, {'amy': 'Sara'}, 'amy'), 'Sara');
    expect(hallLabel(m, {}, 'amy'), 'Student 1');
    expect(hallLabel(m, {}, 'bob'), 'Student 2');
    expect(hallLabel(m, {}, 'zed'), 'Student 3');
    // another phone lists the members in another order: same numbers
    expect(hallLabel(['bob', 'zed', 'amy'], {}, 'zed'), 'Student 3');
  });

  test('HL10: a hall session is read with its flag and all members', () {
    final s = SessionModel.fromMap({
      'members': {'a': true, 'b': true, 'c': true},
      'focusMin': 25,
      'breakMin': 5,
      'cycles': 4,
      'status': 'active',
      'hall': true,
    });
    expect(s.hall, true);
    expect(s.members.length, 3);
    expect(
        SessionModel.fromMap({
          'members': {'a': true, 'b': true},
          'focusMin': 25,
          'breakMin': 5,
          'cycles': 4,
        }).hall,
        false);
  });
}
