import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/models/history_entry.dart';
import 'package:study_together/models/public_profile.dart';
import 'package:study_together/services/friends_logic.dart';

HistoryEntry _h(DateTime at, {bool done = true, int focus = 25, int cycles = 4}) =>
    HistoryEntry(
      sessionId: at.toIso8601String(),
      startedAt: at,
      focusMin: focus,
      breakMin: 5,
      cycles: cycles,
      completed: done,
    );

void main() {
  studyAgainTests();
  group('friend codes', () {
    test('FD1: a new code has 6 characters from the safe alphabet', () {
      final r = Random(7);
      for (var i = 0; i < 200; i++) {
        final c = makeFriendCode(r);
        expect(c.length, 6);
        expect(normalizeFriendCode(c), c); // every generated code is valid
        expect(c.contains(RegExp('[01OIL]')), isFalse);
      }
    });

    test('FD2: typed codes are cleaned up; bad ones are refused', () {
      expect(normalizeFriendCode('4k7-qxp'), '4K7QXP');
      expect(normalizeFriendCode(' 4K7 QXP '), '4K7QXP');
      expect(normalizeFriendCode('4K7QX'), isNull); // too short
      expect(normalizeFriendCode('4K7QXPP'), isNull); // too long
      expect(normalizeFriendCode('4K7QX0'), isNull); // 0 is not used
      expect(normalizeFriendCode('4K7.QX'), isNull); // not a letter/digit
      expect(formatFriendCode('4K7QXP'), '4K7 QXP');
    });
  });

  group('public summary', () {
    final now = DateTime(2026, 12, 5, 20);

    test('FD3: numbers come from completed sessions; empty history is all 0', () {
      final empty = publicStats(const [], now);
      expect(empty['streak'], 0);
      expect(empty['lastDay'], '');
      expect(empty['last7'], [0, 0, 0, 0, 0, 0, 0]);
      expect(empty['day'], '2026-12-05');

      final s = publicStats([
        _h(DateTime(2026, 12, 5, 9)), // today 100 min
        _h(DateTime(2026, 12, 4, 9), focus: 50, cycles: 2), // yesterday 100
        _h(DateTime(2026, 12, 3, 9)), // 100
        _h(DateTime(2026, 12, 3, 22), done: false), // ended early: not counted
        _h(DateTime(2026, 11, 20, 9)), // older than 7 days
      ], now);
      expect(s['streak'], 3);
      expect(s['best'], 3);
      expect(s['lastDay'], '2026-12-05');
      expect(s['sessions'], 5);
      expect(s['completed'], 4);
      expect(s['focusMin'], 400);
      expect(s['finishPct'], 80);
      expect(s['last7'], [0, 0, 0, 0, 100, 100, 100]);
      expect(s['badges'], greaterThanOrEqualTo(2)); // first + 3-day streak
    });

    test('FD4: last 7 days crosses a month end', () {
      final d = lastDays([_h(DateTime(2026, 11, 30, 9))], DateTime(2027, 1, 1), 7);
      expect(d, [0, 0, 0, 0, 0, 0, 0]); // 30 Nov is not in 26 Dec - 1 Jan
      final e = lastDays([_h(DateTime(2026, 11, 30, 9))], DateTime(2026, 12, 2), 7);
      expect(e, [0, 0, 0, 0, 100, 0, 0]); // 26 Nov ... 2 Dec
    });
  });

  group('streak and bars seen by someone else', () {
    test('FD5: same day or the next day: the streak is unchanged', () {
      int s(DateTime today) => streakAsOf(
          streak: 4, rests: 0, lastDay: '2026-12-05', day: '2026-12-05', today: today);
      expect(s(DateTime(2026, 12, 5)), 4);
      expect(s(DateTime(2026, 12, 6)), 4); // today is never "missed"
      expect(s(DateTime(2026, 12, 7)), 0); // 6 Dec missed, no rest night
    });

    test('FD6: rest nights cover missed days, then the streak is lost', () {
      int s(DateTime today) => streakAsOf(
          streak: 9, rests: 1, lastDay: '2026-12-05', day: '2026-12-05', today: today);
      expect(s(DateTime(2026, 12, 7)), 9); // 1 missed, 1 rest
      expect(s(DateTime(2026, 12, 8)), 0); // 2 missed
    });

    test('FD7: published on a day without a session: that day counts as missed', () {
      int s(DateTime today) => streakAsOf(
          streak: 2, rests: 0, lastDay: '2026-12-04', day: '2026-12-05', today: today);
      expect(s(DateTime(2026, 12, 5)), 2);
      expect(s(DateTime(2026, 12, 6)), 0);
      expect(streakAsOf(streak: 0, rests: 2, lastDay: '', day: 'x', today: DateTime(2026)), 0);
      expect(streakAsOf(streak: 3, rests: 0, lastDay: 'bad', day: 'bad', today: DateTime(2026)), 0);
    });

    test('FD8: the 7 bars move forward to today', () {
      const bars = [1, 2, 3, 4, 5, 6, 7];
      expect(last7AsOf(bars, '2026-12-05', DateTime(2026, 12, 5, 23)), bars);
      expect(last7AsOf(bars, '2026-12-05', DateTime(2026, 12, 7)), [3, 4, 5, 6, 7, 0, 0]);
      expect(last7AsOf(bars, '2026-12-05', DateTime(2026, 12, 20)), List.filled(7, 0));
      expect(daysSince('2026-03-28', DateTime(2026, 3, 30)), 2); // across DST
    });
  });

  group('status, order, invites', () {
    const now = 1_800_000_000_000;

    test('FD9: studying beats online; leftovers are offline', () {
      final lit = {'a': now - 60000, 'old': now - const Duration(hours: 22).inMilliseconds};
      final online = {'a': now, 'b': now - 1000, 'old': now};
      expect(presenceOf('a', lit, online, now), Presence.studying);
      expect(presenceOf('b', lit, online, now), Presence.online);
      expect(presenceOf('old', lit, online, now), Presence.online);
      expect(presenceOf('c', lit, online, now), Presence.offline);
      expect(presenceOf('c', null, null, now), Presence.offline);
    });

    test('FD10: Everyone order: studying, online, streak, then name', () {
      final list = [
        (presence: Presence.offline, streak: 30, name: 'Zed'),
        (presence: Presence.online, streak: 1, name: 'amy'),
        (presence: Presence.studying, streak: 0, name: 'Bo'),
        (presence: Presence.online, streak: 5, name: 'Cy'),
        (presence: Presence.online, streak: 1, name: 'Ann'),
      ]..sort(compareStudents);
      expect(list.map((e) => e.name), ['Bo', 'Cy', 'amy', 'Ann', 'Zed']);
    });

    test('FD11: an invite lasts 2 minutes', () {
      expect(inviteLive(now, now), isTrue);
      expect(inviteLive(now - 119000, now), isTrue);
      expect(inviteLive(now - 120000, now), isFalse);
      expect(inviteLive(now + 30000, now), isTrue); // small clock difference
      expect(inviteLive(now + 120000, now), isFalse);
    });
  });

  test('FD12: a profile read from the database never crashes on bad data', () {
    final p = PublicProfile.fromMap('u1', {
      'name': 'Sara',
      'streak': 3,
      'last7': {'0': 10, '6': 50}, // sparse array arrives as a Map
      'best': 'x', // wrong type
    });
    expect(p.name, 'Sara');
    expect(p.last7, [10, 0, 0, 0, 0, 0, 50]);
    expect(p.best, 0);
    expect(PublicProfile.fromMap('u2', {}).name, '');
    expect(PublicProfile.fromMap('u3', {'last7': [1, 2]}).last7, [1, 2, 0, 0, 0, 0, 0]);
  });
}

// ---- Study again (Phase 12.1) ----------------------------------------------------

void studyAgainTests() {
  StudyAgain st({
    bool completed = true,
    String? partner = 'Sara',
    String? me = 'Omar',
    bool friends = false,
    bool theyAsked = false,
    bool sent = false,
  }) =>
      studyAgainState(
        completed: completed,
        partnerName: partner,
        myName: me,
        alreadyFriends: friends,
        theyAsked: theyAsked,
        sent: sent,
      );

  test('SA1: the card shows only after a full session between two nicknames', () {
    expect(st(), StudyAgain.canAsk);
    expect(st(completed: false), StudyAgain.hidden);
    expect(st(partner: null), StudyAgain.hidden); // partner is a guest
    expect(st(me: null), StudyAgain.hidden); // I am a guest
  });

  test('SA2: friends win, then "they asked", then "sent"', () {
    expect(st(friends: true, theyAsked: true, sent: true), StudyAgain.friends);
    expect(st(theyAsked: true, sent: true), StudyAgain.theyAsked);
    expect(st(sent: true), StudyAgain.sent);
  });
}
