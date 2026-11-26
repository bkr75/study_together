// PURE Dart: no Flutter, no Firebase. The Profile night sky (DESIGN.md 6,
// 11.9, 14): one star per session in the user's own history.
import '../models/history_entry.dart';

/// One star: where it sits (fractions 0..1 of the sky) and whether it is
/// lit (completed session) or dim (ended early).
class SkyStar {
  final double x, y;
  final bool lit;
  final bool twin; // shared flame: nobody left during that session
  const SkyStar(this.x, this.y, this.lit, {this.twin = false});
}

/// Most stars drawn; the newest sessions are kept (a phone sky stays calm).
const maxStars = 120;

/// Where a session's star sits. Deterministic: the same session id always
/// lands on the same spot, on every phone and after every restart. Uses the
/// FNV-1a hash, because Dart's String.hashCode may differ between platforms.
/// A 6% margin keeps stars away from the window frame.
(double, double) starSpot(String sessionId) {
  var h = 0x811c9dc5;
  for (final c in sessionId.codeUnits) {
    h ^= c;
    h = (h * 0x01000193) & 0xFFFFFFFF;
  }
  double f(int v) => 0.06 + 0.88 * v / 0xFFFF;
  return (f(h & 0xFFFF), f(h >> 16));
}

/// The stars for a history (newest first, as `watchHistory` gives it).
List<SkyStar> skyStars(List<HistoryEntry> history) => [
  for (final h in history.take(maxStars))
    () {
      final (x, y) = starSpot(h.sessionId);
      return SkyStar(x, y, h.completed, twin: h.completed && h.steady);
    }(),
];

/// "Lamps lit": completed sessions (the big number above the sky).
int lampsLit(List<HistoryEntry> history) =>
    history.where((h) => h.completed).length;
