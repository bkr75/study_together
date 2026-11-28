import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/services/lit_logic.dart';

void main() {
  const now = 1_800_000_000_000; // a fixed "server now" in ms
  const min = 60000;

  test('LT1: nothing lit (no node) -> 0', () {
    expect(litCount(null, now), 0);
    expect(litCount({}, now), 0);
  });

  test('LT2: counts fresh lamps and skips my own', () {
    final lit = {'me': now - 5 * min, 'a': now - 10 * min, 'b': now - 1};
    expect(litCount(lit, now), 3);
    expect(litCount(lit, now, exceptUid: 'me'), 2);
  });

  test('LT3: leftovers older than 21 h and bad values are not counted', () {
    final lit = {
      'old': now - const Duration(hours: 21).inMilliseconds,
      'almost': now - const Duration(hours: 20).inMilliseconds,
      'text': 'yes',
      'nil': null,
    };
    expect(litCount(lit, now), 1); // only "almost"
  });

  test('LT4: a little clock difference is fine, far future is not', () {
    expect(litCount({'a': now + 30000}, now), 1);
    expect(litCount({'a': now + 5 * min}, now), 0);
  });

  test('LT5: the wall note for 0, 1 and many', () {
    expect(litNote(0), 'No lamps lit yet.\nBe the first tonight.');
    expect(litNote(1), '1 lamp is lit\nright now');
    expect(litNote(7), '7 lamps are lit\nright now');
  });
}
