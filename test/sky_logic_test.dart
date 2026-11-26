import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/models/history_entry.dart';
import 'package:study_together/services/sky_logic.dart';

// Profile night sky (DESIGN.md 14): one star per session.

HistoryEntry entry(String id, {bool done = true}) => HistoryEntry(
  sessionId: id,
  startedAt: DateTime(2026, 11, 26),
  focusMin: 25,
  breakMin: 5,
  cycles: 4,
  completed: done,
);

void main() {
  test('K1: the same session id always gives the same spot', () {
    expect(starSpot('-Nabc123'), starSpot('-Nabc123'));
  });

  test('K2: every spot stays inside the 6% margin', () {
    for (var i = 0; i < 500; i++) {
      final (x, y) = starSpot('session-$i');
      expect(x, inInclusiveRange(0.06, 0.94));
      expect(y, inInclusiveRange(0.06, 0.94));
    }
  });

  test('K3: different sessions spread out (no two of 200 on one spot)', () {
    final spots = {for (var i = 0; i < 200; i++) starSpot('s$i')};
    expect(spots.length, 200);
  });

  test('K4: completed = lit star, ended early = dim star; lamps lit counts '
      'completed only', () {
    final h = [entry('a'), entry('b', done: false), entry('c')];
    expect(skyStars(h).map((s) => s.lit), [true, false, true]);
    expect(lampsLit(h), 2);
    expect(lampsLit(const []), 0);
    expect(skyStars(const []), isEmpty);
  });

  test('K5: at most $maxStars stars, the newest kept', () {
    final h = [for (var i = 0; i < maxStars + 30; i++) entry('n$i')];
    final stars = skyStars(h);
    expect(stars.length, maxStars);
    final (x, y) = starSpot('n0'); // newest first, as watchHistory gives it
    expect((stars.first.x, stars.first.y), (x, y));
  });
}
