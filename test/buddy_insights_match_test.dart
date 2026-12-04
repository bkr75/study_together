import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/models/history_entry.dart';
import 'package:study_together/models/session_extras.dart';
import 'package:study_together/services/friends_logic.dart';
import 'package:study_together/services/insights_logic.dart';
import 'package:study_together/services/pairing_logic.dart';

var _n = 0;
HistoryEntry _h(DateTime at,
        {bool done = true,
        String? partner,
        int focus = 25,
        int rest = 5,
        int cycles = 4}) =>
    HistoryEntry(
      sessionId: 's${_n++}',
      startedAt: at,
      focusMin: focus,
      breakMin: rest,
      cycles: cycles,
      completed: done,
      partner: partner,
    );

void main() {
  // ---- Buddy streak (Phase 11.1) ------------------------------------------
  group('buddy streak', () {
    final now = DateTime(2026, 12, 5, 21);

    test('BS1: days in a row with the same friend; today not yet is fine', () {
      final h = [
        _h(DateTime(2026, 12, 4, 20), partner: 'sara'),
        _h(DateTime(2026, 12, 3, 20), partner: 'sara'),
        _h(DateTime(2026, 12, 2, 20), partner: 'sara'),
        _h(DateTime(2026, 12, 5, 9), partner: 'omar'), // someone else today
      ];
      expect(buddyStreak(h, 'sara', now), 3); // 2-4 Dec, today not missed
      expect(buddyStreak(h, 'omar', now), 1);
      expect(buddyStreak(h, 'nobody', now), 0);
    });

    test('BS2: a gap or an ended-early session breaks it', () {
      final h = [
        _h(DateTime(2026, 12, 5, 9), partner: 'sara'),
        _h(DateTime(2026, 12, 4, 9), partner: 'sara', done: false), // not finished
        _h(DateTime(2026, 12, 3, 9), partner: 'sara'),
      ];
      expect(buddyStreak(h, 'sara', now), 1);
      expect(buddyStreak([_h(DateTime(2026, 12, 3, 9), partner: 'sara')], 'sara', now), 0);
    });

    test('BS3: labels: streak, count, or nothing; old entries have no partner', () {
      final h = [
        _h(DateTime(2026, 12, 5, 9), partner: 'sara'),
        _h(DateTime(2026, 12, 4, 9), partner: 'sara'),
        _h(DateTime(2026, 11, 1, 9), partner: 'omar', done: false),
        _h(DateTime(2026, 11, 2, 9), partner: 'omar'),
        _h(DateTime(2026, 11, 3, 9)), // older entry without a partner
      ];
      expect(togetherLabel(h, 'sara', now), '2 days together');
      expect(togetherLabel(h, 'omar', now), 'Studied together 2 times');
      expect(togetherLabel([_h(DateTime(2026, 1, 1), partner: 'x')], 'x', now),
          'Studied together once');
      expect(togetherLabel(h, 'nobody', now), isNull);
      expect(HistoryEntry.fromMap('s', {
        'startedAt': 0, 'focusMin': 25, 'breakMin': 5, 'cycles': 4,
        'completed': true, 'partner': 42, // wrong type -> ignored
      }).partner, isNull);
    });
  });

  // ---- Smart matching (Phase 11.2) ----------------------------------------
  group('smart matching', () {
    test('SM1: queue key per kind of work; none or "other" = everyone', () {
      expect(queueIdFor('25-5', 'code'), '25-5_code');
      expect(queueIdFor('c40-8-3', 'read'), 'c40-8-3_read');
      expect(queueIdFor('25-5', null), '25-5');
      expect(queueIdFor('25-5', 'other'), '25-5');
      for (final i in intentLabels.keys) {
        // only letters, digits, "-" and "_": a valid Firebase key
        expect(RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(queueIdFor('50-10', i)), isTrue);
      }
    });

    test('SM2: widen to everyone after 30 s, never from the plain queue', () {
      bool w(String q, int s) =>
          shouldWiden(queueId: q, presetId: '25-5', waited: Duration(seconds: s));
      expect(w('25-5_code', 29), isFalse);
      expect(w('25-5_code', 30), isTrue);
      expect(w('25-5_code', 90), isTrue);
      expect(w('25-5', 90), isFalse); // already the queue for everyone
    });

    test('SM3: every kind of work that gets its own queue has a waiting text', () {
      for (final i in intentLabels.keys) {
        expect(queueIdFor('25-5', i) == '25-5' || intentDoing.containsKey(i), isTrue);
      }
    });
  });

  // ---- Focus insights (Phase 11.3) ----------------------------------------
  group('focus insights', () {
    final now = DateTime(2026, 12, 5, 22); // a Saturday

    test('IN1: fewer than 3 completed sessions: no insights yet', () {
      expect(focusInsights([], now), isEmpty);
      expect(
          focusInsights([
            _h(DateTime(2026, 12, 1, 21)),
            _h(DateTime(2026, 12, 2, 21)),
            _h(DateTime(2026, 12, 3, 21), done: false),
          ], now),
          isEmpty);
    });

    test('IN2: best time of day, in 3-hour blocks', () {
      final ins = focusInsights([
        _h(DateTime(2026, 12, 1, 21, 30)),
        _h(DateTime(2026, 12, 2, 22)),
        _h(DateTime(2026, 12, 3, 9)),
      ], now);
      expect(ins.first.kind, InsightKind.time);
      expect(ins.first.text, 'You focus most between 9 pm and midnight.');
      expect(hourLabel(0), 'midnight');
      expect(hourLabel(12), 'noon');
      expect(hourLabel(6), '6 am');
    });

    test('IN3: finish rate per length and a tip when one stands out', () {
      final ins = focusInsights([
        _h(DateTime(2026, 12, 1, 20)), // 25/5 x4: 2 of 2 finished
        _h(DateTime(2026, 12, 2, 20)),
        _h(DateTime(2026, 12, 3, 20), focus: 50, rest: 10, cycles: 2), // 50/10: 1 of 3
        _h(DateTime(2026, 12, 4, 20), focus: 50, rest: 10, cycles: 2, done: false),
        _h(DateTime(2026, 12, 5, 20), focus: 50, rest: 10, cycles: 2, done: false),
      ], now);
      final length = ins.firstWhere((i) => i.kind == InsightKind.length);
      expect(length.text,
          'You finish 100% of your 25 / 5 sessions, but only 33% of 50 / 10.');
      expect(ins.last.kind, InsightKind.tip);
      expect(ins.last.text, 'Tip: 25 / 5 suits you best. Try it next time.');
    });

    test('IN4: close finish rates: no tip; custom lengths keep their cycles', () {
      final ins = focusInsights([
        _h(DateTime(2026, 12, 1, 20)),
        _h(DateTime(2026, 12, 2, 20)),
        _h(DateTime(2026, 12, 3, 20), focus: 40, rest: 8, cycles: 3),
        _h(DateTime(2026, 12, 4, 20), focus: 40, rest: 8, cycles: 3),
      ], now);
      expect(ins.any((i) => i.kind == InsightKind.tip), isFalse);
      expect(ins.firstWhere((i) => i.kind == InsightKind.length).text,
          'You finish most sessions whatever the length (100-100%).');
      expect(lengthLabel(_h(now, focus: 40, rest: 8, cycles: 3)), '40 / 8 x3');
    });

    test('IN5: strongest weekday and this week against the week before', () {
      final ins = focusInsights([
        _h(DateTime(2026, 11, 24, 20)), // Tuesday, the week before: 100 min
        _h(DateTime(2026, 12, 1, 20)), // Tuesday, this week
        _h(DateTime(2026, 12, 1, 22)), // Tuesday, this week
        _h(DateTime(2026, 12, 3, 20)), // Thursday, this week -> 300 min
      ], now);
      expect(ins.firstWhere((i) => i.kind == InsightKind.day).text,
          'Your strongest day is Tuesday.');
      expect(ins.firstWhere((i) => i.kind == InsightKind.trend).text,
          '200% more focus than the week before.');
    });

    test('IN6: less focus this week; no trend without a week before', () {
      final less = focusInsights([
        _h(DateTime(2026, 11, 25, 20)),
        _h(DateTime(2026, 11, 26, 20)),
        _h(DateTime(2026, 12, 2, 20)),
      ], now);
      expect(less.firstWhere((i) => i.kind == InsightKind.trend).text,
          '50% less focus than the week before.');
      final none = focusInsights([
        _h(DateTime(2026, 12, 2, 20)),
        _h(DateTime(2026, 12, 3, 20)),
        _h(DateTime(2026, 12, 4, 20)),
      ], now);
      expect(none.any((i) => i.kind == InsightKind.trend), isFalse);
    });
  });
}
