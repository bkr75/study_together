// PURE Dart: no Firebase. "Lamps lit now" (DESIGN.md 25): how many students
// are in a study session right now, shown on Home as a number only (no names,
// no list, no ranking).

/// An entry older than this is a leftover (the longest possible session,
/// 8 x (120 + 30) min, is 20 h), so it is not counted even if it was never
/// removed.
const litMaxAge = Duration(hours: 21);

/// Counts the lit lamps in the `lit` node ({uid: server ms when lit}).
/// Skips me ([exceptUid]: Home shows OTHER students), bad values, leftovers
/// and times in the future (more than a minute of clock difference).
int litCount(Map<Object?, Object?>? lit, int nowMs, {String? exceptUid}) {
  if (lit == null) return 0;
  var n = 0;
  lit.forEach((uid, at) {
    if (uid == exceptUid || at is! num) return;
    final age = nowMs - at.toInt();
    if (age >= -60000 && age < litMaxAge.inMilliseconds) n++;
  });
  return n;
}

/// The note on Home's wall, on two short lines.
String litNote(int n) => switch (n) {
  0 => 'No lamps lit yet.\nBe the first tonight.',
  1 => '1 lamp is lit\nright now',
  _ => '$n lamps are lit\nright now',
};
