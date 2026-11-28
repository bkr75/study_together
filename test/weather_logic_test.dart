import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/services/weather_logic.dart';

void main() {
  test('W1: stableHash is FNV-1a 32 bit (published test values)', () {
    expect(stableHash(''), 0x811c9dc5);
    expect(stableHash('a'), 0xe40c292c);
    expect(stableHash('foobar'), 0xbf9cf968);
  });

  test('W2: the same session always gets the same sky (both phones)', () {
    const id = '-OBx3kQz9_session';
    expect(skyFor(id), skyFor(id));
  });

  test('W3: across many sessions every kind of sky appears', () {
    final seen = {for (var i = 0; i < 200; i++) skyFor('session-$i')};
    expect(seen, Sky.values.toSet());
  });

  test('W4: no shooting stars behind rain or snow clouds', () {
    for (var ms = 0; ms < 120000; ms += 250) {
      expect(shootingStar(Sky.rain, ms), isNull);
      expect(shootingStar(Sky.snow, ms), isNull);
    }
  });

  test('W5: a meteor every 9 s, a clear-night star every 40 s, '
      'each crossing in 1.2 s', () {
    expect(shootingStar(Sky.meteors, 9000), 0);
    expect(shootingStar(Sky.meteors, 9600), closeTo(0.5, 1e-9));
    expect(shootingStar(Sky.meteors, 10200), isNull); // already gone
    expect(shootingStar(Sky.clear, 40000), 0);
    expect(shootingStar(Sky.clear, 20000), isNull);
  });

  test('W6: drops and flakes stay inside the window and repeat with the '
      'fall time', () {
    for (final sky in [Sky.rain, Sky.snow]) {
      for (var i = 0; i < particleCount; i++) {
        for (var ms = 0; ms < 20000; ms += 333) {
          final (x, y) = particleAt(sky, i, ms);
          expect(x, inInclusiveRange(0, 1));
          expect(y, inInclusiveRange(0, 1));
        }
      }
    }
    expect(particleAt(Sky.rain, 3, 1000), particleAt(Sky.rain, 3, 1900));
    expect(particleAt(Sky.snow, 3, 1000), particleAt(Sky.snow, 3, 8000));
  });
}
