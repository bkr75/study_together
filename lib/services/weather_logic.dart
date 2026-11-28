// PURE Dart: no Firebase, no Flutter. "Same window, same weather"
// (DESIGN.md 24): both partners look out of the same window. The session id
// picks the sky, and every raindrop, snowflake and shooting star is placed
// from the shared server time, so a shooting star crosses both windows in
// the same second. Nothing is stored or sent.
import 'dart:math' as math;

enum Sky { clear, rain, snow, meteors }

/// Words for the caption under the lamps ("Outside your shared window: ...").
const skyName = {
  Sky.clear: 'a clear night',
  Sky.rain: 'soft rain',
  Sky.snow: 'falling snow',
  Sky.meteors: 'a meteor shower',
};

/// FNV-1a, 32 bit. Dart's own String.hashCode is NOT the same on every
/// platform (Android vs web), and both phones must agree, so we use a
/// published hash with known test values.
int stableHash(String s) {
  var h = 0x811c9dc5;
  for (final c in s.codeUnits) {
    h ^= c;
    // h * 0x01000193 (the FNV prime = 2^24 + 0x193), written so that no
    // step goes above 2^53: on the web ints are JavaScript doubles, and a
    // plain multiply would lose digits there and give the web partner a
    // different sky.
    h = (((h << 24) & 0xffffffff) + h * 0x193) & 0xffffffff;
  }
  return h;
}

/// The sky for a session: the same on both phones, different between
/// sessions.
Sky skyFor(String sessionId) =>
    Sky.values[stableHash(sessionId) % Sky.values.length];

/// How long a shooting star takes to cross the window.
const shootingStarLength = Duration(milliseconds: 1200);

/// Progress (0..1) of a shooting star crossing the window at [serverMs]
/// (server time, ms since 1970), or null when none is in the sky. A meteor
/// shower has one every 9 s, a clear night one every 40 s, rain and snow
/// none (clouds).
double? shootingStar(Sky sky, int serverMs) {
  final every = switch (sky) {
    Sky.meteors => 9000,
    Sky.clear => 40000,
    Sky.rain || Sky.snow => null,
  };
  if (every == null) return null;
  final at = serverMs % every;
  final len = shootingStarLength.inMilliseconds;
  return at < len ? at / len : null;
}

/// Number of drops or flakes drawn at once.
const particleCount = 16;

/// Where drop or flake [i] is at [serverMs], as fractions of the window
/// (x, y in 0..1, y = 0 at the top). Rain falls in 0.9 s with a slant,
/// snow in 7 s with a gentle sway. Each one starts at its own offset so
/// they do not fall in a line.
(double, double) particleAt(Sky sky, int i, int serverMs) {
  final period = sky == Sky.rain ? 900 : 7000;
  final offset = (stableHash('p$i') % 1000) / 1000;
  final y = ((serverMs % period) / period + offset) % 1.0;
  final column = (i + 0.5) / particleCount;
  // Rain slants a little as it falls; snow sways gently from side to side.
  final x = sky == Sky.rain
      ? column + 0.06 * y
      : column + 0.025 * math.sin(2 * math.pi * (2 * y + offset));
  return (x.clamp(0.0, 1.0), y);
}
