import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/services/glow_logic.dart';

void main() {
  group('glowFor', () {
    test('G1: studying -> full warm glow', () {
      final g = glowFor('studying');
      expect(g.level, 1.0);
      expect(g.tint, GlowTint.warm);
    });
    test('G2: break -> 35% cool glow', () {
      final g = glowFor('break');
      expect(g.level, 0.35);
      expect(g.tint, GlowTint.cool);
    });
    test('G3: ended -> lamp out', () {
      final g = glowFor('ended');
      expect(g.level, 0.0);
      expect(g.tint, GlowTint.none);
    });
    test('G4: unknown, empty or null -> lamp out', () {
      for (final s in ['sleeping', '', 'STUDYING', null]) {
        expect(glowFor(s).level, 0.0, reason: '$s');
        expect(glowFor(s).tint, GlowTint.none, reason: '$s');
      }
    });
  });

  group('progressLabel', () {
    test('G5: minutes, seconds and partner studying', () {
      expect(progressLabel(const Duration(minutes: 18, seconds: 42), 'studying'),
          '18 minutes 42 seconds remaining, partner studying');
    });
    test('G6: singular units and partner on a break', () {
      expect(progressLabel(const Duration(minutes: 1, seconds: 1), 'break'),
          '1 minute 1 second remaining, partner on a break');
    });
    test('G7: seconds round up like the countdown (00:01, not 00:00)', () {
      expect(progressLabel(const Duration(milliseconds: 200), 'ended'),
          '0 minutes 1 second remaining, partner left');
    });
    test('G8: zero/negative and unknown partner state', () {
      expect(progressLabel(Duration.zero, null),
          '0 minutes 0 seconds remaining, partner joining');
      expect(progressLabel(const Duration(seconds: -5), 'x'),
          '0 minutes 0 seconds remaining, partner joining');
    });
  });

  group('cycleDots (25/5 x 4 unless stated)', () {
    const d = DotState.done, c = DotState.current, u = DotState.upcoming;
    List<DotState> dots(Duration e, [int f = 25, int b = 5, int n = 4]) =>
        cycleDots(e, f, b, n);
    test('D1: start -> first current, rest upcoming', () {
      expect(dots(Duration.zero), [c, u, u, u]);
    });
    test('D2: break of cycle 1 is still cycle 1', () {
      expect(dots(const Duration(minutes: 27)), [c, u, u, u]);
    });
    test('D3: boundary into cycle 2 (30 min)', () {
      expect(dots(const Duration(minutes: 30)), [d, c, u, u]);
    });
    test('D4: last cycle', () {
      expect(dots(const Duration(minutes: 100)), [d, d, d, c]);
    });
    test('D5: finished -> all done', () {
      expect(dots(const Duration(minutes: 120)), [d, d, d, d]);
      expect(dots(const Duration(hours: 9)), [d, d, d, d]);
    });
    test('D6: negative elapsed counts as start; cycles = 1', () {
      expect(dots(const Duration(seconds: -4)), [c, u, u, u]);
      expect(dots(const Duration(minutes: 10), 25, 5, 1), [c]);
    });
  });
}
