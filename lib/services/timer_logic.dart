// PURE Dart: no Firebase. Everything is derived from how much time has passed
// since the session started (section 7: derive, don't store).
// Each cycle = focus then break; the last cycle also ends with its break.

// "rest" instead of "break" because break is a Dart keyword.
enum Phase { focus, rest, finished }

Duration _clamp(Duration elapsed) =>
    elapsed.isNegative ? Duration.zero : elapsed;

Phase currentPhase(Duration elapsed, int focusMin, int breakMin, int cycles) {
  final e = _clamp(elapsed).inMilliseconds;
  final cycleMs = Duration(minutes: focusMin + breakMin).inMilliseconds;
  if (e >= cycleMs * cycles) return Phase.finished;
  final inCycle = e % cycleMs; // position inside the current cycle
  return inCycle < Duration(minutes: focusMin).inMilliseconds
      ? Phase.focus
      : Phase.rest;
}

Duration remainingInPhase(
    Duration elapsed, int focusMin, int breakMin, int cycles) {
  final e = _clamp(elapsed).inMilliseconds;
  final focusMs = Duration(minutes: focusMin).inMilliseconds;
  final cycleMs = Duration(minutes: focusMin + breakMin).inMilliseconds;
  final inCycle = e % cycleMs;
  switch (currentPhase(elapsed, focusMin, breakMin, cycles)) {
    case Phase.focus:
      return Duration(milliseconds: focusMs - inCycle);
    case Phase.rest:
      return Duration(milliseconds: cycleMs - inCycle);
    case Phase.finished:
      return Duration.zero;
  }
}

/// 1-based cycle number; stays at the last cycle once finished.
int currentCycle(Duration elapsed, int focusMin, int breakMin, int cycles) {
  final cycleMs = Duration(minutes: focusMin + breakMin).inMilliseconds;
  final n = _clamp(elapsed).inMilliseconds ~/ cycleMs + 1;
  return n > cycles ? cycles : n;
}
