// PURE Dart: no Flutter, no Firebase. How bright each lamp is (DESIGN.md 1).
import 'timer_logic.dart';

/// warm = studying, cool = on a break, flicker = left the app during focus
/// (shared flame, DESIGN.md 17), none = lamp out.
enum GlowTint { warm, cool, flicker, none }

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
  // Shown only after the 10 s grace (flame_logic.shownState): dim, and the
  // painter makes it flicker; it is still on, the student can come back.
  'away' => const GlowSpec(0.3, GlowTint.flicker),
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
    'away' => 'partner away from the app',
    _ => 'partner joining',
  };
  return '${unit(secs ~/ 60, 'minute')} ${unit(secs % 60, 'second')} '
      'remaining, $partner';
}

/// One dot per cycle under the timer (DESIGN.md 11.3).
enum DotState { done, current, upcoming }

/// Read-only use of the existing timer functions: cycles before the current
/// one are done, the current one (focus or its break) is current, the rest
/// are upcoming. Once the session is finished every dot is done.
List<DotState> cycleDots(
    Duration elapsed, int focusMin, int breakMin, int cycles) {
  final finished =
      currentPhase(elapsed, focusMin, breakMin, cycles) == Phase.finished;
  final now = currentCycle(elapsed, focusMin, breakMin, cycles);
  return [
    for (var i = 1; i <= cycles; i++)
      finished || i < now
          ? DotState.done
          : (i == now ? DotState.current : DotState.upcoming),
  ];
}
