import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/models/history_entry.dart';
import 'package:study_together/services/badge_logic.dart';
import 'package:study_together/services/streak_logic.dart';

HistoryEntry s(
  DateTime at, {
  int focus = 25,
  int rest = 5,
  int cycles = 4,
  bool completed = true,
}) => HistoryEntry(
  sessionId: 's',
  startedAt: at,
  focusMin: focus,
  breakMin: rest,
  cycles: cycles,
  completed: completed,
);

DateTime day(int d) => DateTime(2026, 11, d, 10);

void main() {
  milestoneTests();
  group('longestStreak', () {
    test('B1: empty -> 0; duplicates on one day count once', () {
      expect(longestStreak([]), 0);
      expect(longestStreak([day(3), DateTime(2026, 11, 3, 22)]), 1);
    });
    test('B2: best run is kept even after a gap (order does not matter)', () {
      expect(longestStreak([day(10), day(1), day(3), day(2), day(11)]), 3);
    });
    test('B3: run continues across a month end', () {
      expect(
        longestStreak([
          DateTime(2026, 11, 30),
          DateTime(2026, 12, 1),
          DateTime(2026, 12, 2),
        ]),
        3,
      );
    });
  });

  group('earnedBadges', () {
    test('B4: no history or only ended-early sessions -> no badges', () {
      expect(earnedBadges([]), isEmpty);
      expect(earnedBadges([s(day(1), completed: false)]), isEmpty);
    });
    test('B5: one completed 25/5 -> only "first"', () {
      expect(earnedBadges([s(day(1))]), {'first'});
    });
    test('B6: 3 days in a row -> streak3; 2 days -> not', () {
      expect(earnedBadges([s(day(1)), s(day(2))]), isNot(contains('streak3')));
      expect(
        earnedBadges([s(day(1)), s(day(2)), s(day(3))]),
        contains('streak3'),
      );
    });
    test('B7: 10 completed -> ten; 9 completed + 1 ended early -> not', () {
      final nine = [for (var i = 0; i < 9; i++) s(day(1))];
      expect(earnedBadges(nine), isNot(contains('ten')));
      expect(
        earnedBadges([...nine, s(day(1), completed: false)]),
        isNot(contains('ten')),
      );
      expect(earnedBadges([...nine, s(day(1))]), contains('ten'));
    });
    test('B8: completed 50/10 -> deep; ended-early 50/10 -> not', () {
      expect(
        earnedBadges([s(day(1), focus: 50, rest: 10, cycles: 2)]),
        contains('deep'),
      );
      expect(
        earnedBadges([
          s(day(1), focus: 50, rest: 10, cycles: 2, completed: false),
        ]),
        isNot(contains('deep')),
      );
    });
    test('B9: 300 focus minutes -> hours5; 295 -> not', () {
      // 3 x (25 x 4) = 300 minutes; 2 x 100 + 5 x 19 = 295 minutes
      expect(
        earnedBadges([s(day(1)), s(day(1)), s(day(1))]),
        contains('hours5'),
      );
      expect(
        earnedBadges([s(day(1)), s(day(1)), s(day(1), focus: 5, cycles: 19)]),
        isNot(contains('hours5')),
      );
    });
  });
}

void milestoneTests() {
  group('nextMilestone', () {
    test('B20: nothing yet -> first session, 0 of 1', () {
      final m = nextMilestone([])!;
      expect(m.badge.id, 'first');
      expect((m.progress, m.goal), (0, 1));
    });
    test('B21: 4 finished sessions on 4 days -> 3-day streak is earned, '
        'next is 10 sessions at 4 of 10', () {
      final h = [for (var d = 1; d <= 4; d++) s(day(d))];
      final m = nextMilestone(h)!;
      expect(m.badge.id, 'ten');
      expect(m.progress, 4);
      expect(m.fraction, closeTo(0.4, 1e-9));
    });
    test('B22: ended-early sessions do not count towards progress', () {
      final m = nextMilestone([s(day(1), completed: false)])!;
      expect(m.badge.id, 'first');
      expect(m.progress, 0);
    });
    test('B23: every badge earned -> null', () {
      final h = [
        for (var d = 1; d <= 10; d++) s(day(d), focus: 50, rest: 10, cycles: 2),
      ];
      expect(nextMilestone(h), isNull);
    });
  });
}
