import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/models/history_entry.dart';
import 'package:study_together/models/session_extras.dart';
import 'package:study_together/models/session_model.dart';

// Intent / check-in / kudos loop (DESIGN.md 16).

Map<String, Object?> session(Map<String, Object?> extra) => {
  'members': {'a': true, 'b': true},
  'focusMin': 25,
  'breakMin': 5,
  'cycles': 4,
  'startedAt': 1000,
  'status': 'active',
  'states': {'a': 'studying'},
  ...extra,
};

void main() {
  test('I1: only ids from the fixed lists are valid', () {
    for (final id in intentLabels.keys) {
      expect(isIntent(id), isTrue);
    }
    expect(isIntent('Revise'), isFalse); // the label is not an id
    expect(isIntent('hack'), isFalse);
    expect(isIntent(null), isFalse);
    expect(isIntent(3), isFalse);
    expect(isOutcome('finished'), isTrue);
    expect(isOutcome('steady'), isFalse);
    expect(isKudos('steady'), isTrue);
    expect(isKudos('finished'), isFalse);
  });

  test('I2: SessionModel reads intents, outcomes and kudos and drops bad '
      'values', () {
    final s = SessionModel.fromMap(session({
      'intents': {'a': 'code', 'b': 'free text!'},
      'outcomes': {'a': 'progress'},
      'kudos': {'b': 'great', 'a': 42},
    }));
    expect(s.intents, {'a': 'code'});
    expect(s.outcomes, {'a': 'progress'});
    expect(s.kudos, {'b': 'great'});
  });

  test('I3: a session without the new fields still loads (older sessions)',
      () {
    final s = SessionModel.fromMap(session({}));
    expect(s.intents, isEmpty);
    expect(s.outcomes, isEmpty);
    expect(s.kudos, isEmpty);
  });

  test('I4: history keeps a valid intent/outcome, ignores bad or missing', () {
    final base = {
      'startedAt': 1000,
      'focusMin': 25,
      'breakMin': 5,
      'cycles': 4,
      'completed': true,
    };
    final good = HistoryEntry.fromMap(
        's1', {...base, 'intent': 'read', 'outcome': 'finished'});
    expect(good.intent, 'read');
    expect(good.outcome, 'finished');
    final bad =
        HistoryEntry.fromMap('s2', {...base, 'intent': 'x', 'outcome': 7});
    expect(bad.intent, isNull);
    expect(bad.outcome, isNull);
    final old = HistoryEntry.fromMap('s3', base);
    expect(old.intent, isNull);
    expect(old.outcome, isNull);
  });
}
