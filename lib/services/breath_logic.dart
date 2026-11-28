// PURE Dart: no Firebase. "Breathe together" (DESIGN.md 23): during a break
// both partners are guided through the same breathing rhythm at the same
// moment. Nothing is sent: each phone derives the rhythm from the time since
// the break started on the shared server clock (like the timer, section 7),
// so two phones always agree.
import 'timer_logic.dart';

enum BreathStep { inhale, hold, exhale }

/// Seconds per step: in 4, hold 4, out 6. A longer out-breath than in-breath
/// is the calming part (paced breathing); 14 s per breath, about 4 a minute.
const breathSeconds = {
  BreathStep.inhale: 4,
  BreathStep.hold: 4,
  BreathStep.exhale: 6,
};

const breathCycle = Duration(seconds: 14);

const breathCue = {
  BreathStep.inhale: 'Breathe in',
  BreathStep.hold: 'Hold',
  BreathStep.exhale: 'Breathe out',
};

class BreathState {
  final BreathStep step;

  /// How full the lungs are: 0 empty .. 1 full. Grows while breathing in,
  /// stays at 1 while holding, shrinks while breathing out.
  final double fullness;

  /// Whole seconds left in this step (4, 3, 2, 1), for the countdown.
  final int secondsLeft;
  const BreathState(this.step, this.fullness, this.secondsLeft);
}

/// Where in the breath we are, [t] after the break started. Before the start
/// counts as the start.
BreathState breathAt(Duration t) {
  final ms = (t.isNegative ? 0 : t.inMilliseconds) % breathCycle.inMilliseconds;
  var from = 0;
  for (final step in BreathStep.values) {
    final len = breathSeconds[step]! * 1000;
    if (ms < from + len) {
      final done = (ms - from) / len; // 0..1 through this step
      final left = ((from + len - ms) / 1000).ceil();
      final fullness = switch (step) {
        BreathStep.inhale => done,
        BreathStep.hold => 1.0,
        BreathStep.exhale => 1 - done,
      };
      return BreathState(step, fullness, left);
    }
    from += len;
  }
  throw StateError('unreachable: the steps fill the cycle');
}

/// Time since the current break started, or null outside a break. Uses the
/// same session numbers as the timer, so it is the same on both phones.
Duration? timeIntoBreak(
  Duration elapsed,
  int focusMin,
  int breakMin,
  int cycles,
) {
  if (currentPhase(elapsed, focusMin, breakMin, cycles) != Phase.rest) {
    return null;
  }
  final cycleMs = Duration(minutes: focusMin + breakMin).inMilliseconds;
  final inCycle = elapsed.inMilliseconds % cycleMs;
  return Duration(milliseconds: inCycle - focusMin * 60000);
}
