// PURE Dart: no Flutter, no Firebase. How bright each lamp is (DESIGN.md 1).

/// warm = studying, cool = on a break, none = lamp out.
enum GlowTint { warm, cool, none }

/// Brightness (0.0 = out, 1.0 = full glow) and tint of one lamp.
class GlowSpec {
  final double level;
  final GlowTint tint;
  const GlowSpec(this.level, this.tint);
}

/// A lamp follows the status that is already in the database
/// (sessions/{id}/states/{uid}): studying = full glow, break = 35% and cooler,
/// ended or anything unknown (not joined yet, a bad value) = out.
GlowSpec glowFor(String? state) => switch (state) {
  'studying' => const GlowSpec(1.0, GlowTint.warm),
  'break' => const GlowSpec(0.35, GlowTint.cool),
  _ => const GlowSpec(0.0, GlowTint.none),
};

/// Screen-reader text for the session progress line, e.g.
/// "18 minutes 42 seconds remaining, partner studying". Seconds are rounded
/// up, the same way as the countdown on screen.
String progressLabel(Duration left, String? partnerState) {
  final secs = left.isNegative ? 0 : (left.inMilliseconds + 999) ~/ 1000;
  String unit(int n, String word) => '$n $word${n == 1 ? '' : 's'}';
  final partner = switch (partnerState) {
    'studying' => 'partner studying',
    'break' => 'partner on a break',
    'ended' => 'partner left',
    _ => 'partner joining',
  };
  return '${unit(secs ~/ 60, 'minute')} ${unit(secs % 60, 'second')} '
      'remaining, $partner';
}
