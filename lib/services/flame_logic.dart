// PURE Dart: no Flutter, no Firebase. "Shared flame" (DESIGN.md 17): if a
// student leaves the app during focus, their lamp flickers on the partner's
// phone; if neither left, the session's star is a twin star.
import 'timer_logic.dart';

/// A quick look away (answering one message) is not counted or shown.
const awayGrace = Duration(seconds: 10);

/// Leaving the app only counts during focus, after the 3-2-1 (breaks are
/// for leaving; before the lamps are lit nothing has started).
bool shouldMarkAway(Phase phase, {required bool igniting}) =>
    phase == Phase.focus && !igniting;

/// Partner side: the lamp flickers once the partner has been away for the
/// whole grace period, measured on the server clock (both phones agree).
bool isFlickering(String? state, int? awaySinceMs, int serverNowMs) =>
    state == 'away' &&
    awaySinceMs != null &&
    serverNowMs - awaySinceMs >= awayGrace.inMilliseconds;

/// The state a lamp shows: "away" inside the grace period still looks like
/// studying, so a quick glance at a message never reaches the partner.
String? shownState(String? state, int? awaySinceMs, int serverNowMs) =>
    state != 'away'
    ? state
    : (isFlickering(state, awaySinceMs, serverNowMs) ? 'away' : 'studying');

/// My side: did this absence count (and so flicker for my partner)?
bool countsAsAway(Duration absence) => absence >= awayGrace;

/// Twin star: every member stayed (no counted absence at all).
bool steadyFlame(List<String> members, Map<String, int> awayCount) =>
    members.isNotEmpty && members.every((m) => (awayCount[m] ?? 0) == 0);

/// "Steady flame · 18 min" under the timer: whole minutes since the flame
/// last flickered (or since the lamps were lit). Never negative.
int steadyMinutes(DateTime since, DateTime now) {
  final d = now.difference(since);
  return d.isNegative ? 0 : d.inMinutes;
}

// ---- Calm session (DESIGN.md 19) ----

/// How long after the last touch the extras fade during focus.
const calmAfter = Duration(seconds: 5);

/// Whether the quick messages and the End / Report buttons are shown.
/// Hidden only during focus, after the 3-2-1, when nobody touched the
/// screen recently, and never for a screen-reader user (they cannot see a
/// fade, and must always reach "End session").
bool controlsShown({
  required bool focus,
  required bool igniting,
  required bool recentlyTouched,
  required bool screenReader,
}) => !focus || igniting || recentlyTouched || screenReader;
