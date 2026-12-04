// PURE Dart: no Firebase. Focus insights (Phase 11.3): Journey reads the
// student's OWN history and turns it into a few plain sentences. Nothing is
// stored; everything is computed on the phone each time.
import '../models/history_entry.dart';

enum InsightKind { time, length, day, trend, tip }

class Insight {
  final InsightKind kind;
  final String text;
  const Insight(this.kind, this.text);
}

/// Insights need a little data to mean anything.
const insightsMinSessions = 3;

const _days = [
  'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
];

/// 0 -> "midnight", 12 -> "noon", 21 -> "9 pm", 6 -> "6 am".
String hourLabel(int h) {
  final x = h % 24;
  if (x == 0) return 'midnight';
  if (x == 12) return 'noon';
  return x < 12 ? '$x am' : '${x - 12} pm';
}

/// "25 / 5", or "40 / 8 x3" for a custom length (its cycles are part of it).
String lengthLabel(HistoryEntry h) => h.presetId.startsWith('c')
    ? '${h.focusMin} / ${h.breakMin} x${h.cycles}'
    : '${h.focusMin} / ${h.breakMin}';

/// The most useful sentences about MY focus, at most one of each kind, in
/// this order: best time, finish rate by length, best day, this week vs the
/// week before, a tip. Empty until [insightsMinSessions] completed sessions.
List<Insight> focusInsights(List<HistoryEntry> history, DateTime now) {
  final done = history.where((h) => h.completed).toList();
  if (done.length < insightsMinSessions) return const [];
  final out = <Insight>[];

  // 1. Best time of day: minutes per 3-hour block (local time).
  final blocks = List.filled(8, 0);
  for (final h in done) {
    blocks[h.startedAt.toLocal().hour ~/ 3] += h.focusMin * h.cycles;
  }
  var best = 0;
  for (var i = 1; i < 8; i++) {
    if (blocks[i] > blocks[best]) best = i; // ties: the earlier block
  }
  out.add(Insight(InsightKind.time,
      'You focus most between ${hourLabel(best * 3)} and ${hourLabel(best * 3 + 3)}.'));

  // 2. Finish rate per length (ended-early sessions count here), lengths
  //    with at least 2 sessions only.
  final byLength = <String, List<HistoryEntry>>{};
  for (final h in history) {
    byLength.putIfAbsent(lengthLabel(h), () => []).add(h);
  }
  final rates = <String, int>{
    for (final e in byLength.entries)
      if (e.value.length >= 2)
        e.key: (100 * e.value.where((h) => h.completed).length / e.value.length)
            .round(),
  };
  String? bestLength;
  if (rates.length >= 2) {
    final sorted = rates.entries.toList()
      ..sort((a, b) => b.value != a.value
          ? b.value.compareTo(a.value)
          : byLength[b.key]!.length.compareTo(byLength[a.key]!.length));
    final hi = sorted.first, lo = sorted.last;
    if (hi.value - lo.value >= 20) {
      out.add(Insight(InsightKind.length,
          'You finish ${hi.value}% of your ${hi.key} sessions, but only ${lo.value}% of ${lo.key}.'));
      bestLength = hi.key;
    } else {
      out.add(Insight(InsightKind.length,
          'You finish most sessions whatever the length (${lo.value}-${hi.value}%).'));
    }
  } else if (rates.length == 1) {
    final r = rates.entries.first;
    out.add(Insight(InsightKind.length,
        'You finish ${r.value}% of your ${r.key} sessions.'));
  }

  // 3. Strongest weekday (needs sessions on at least 2 different days).
  final perDay = List.filled(7, 0);
  for (final h in done) {
    perDay[h.startedAt.toLocal().weekday - 1] += h.focusMin * h.cycles;
  }
  if (perDay.where((m) => m > 0).length >= 2) {
    var d = 0;
    for (var i = 1; i < 7; i++) {
      if (perDay[i] > perDay[d]) d = i;
    }
    out.add(Insight(InsightKind.day, 'Your strongest day is ${_days[d]}.'));
  }

  // 4. The last 7 days against the 7 days before them.
  final l = now.toLocal();
  final today = DateTime(l.year, l.month, l.day);
  final weekStart = DateTime(today.year, today.month, today.day - 6);
  final prevStart = DateTime(today.year, today.month, today.day - 13);
  var thisWeek = 0, lastWeek = 0;
  for (final h in done) {
    final t = h.startedAt.toLocal();
    final day = DateTime(t.year, t.month, t.day);
    if (!day.isBefore(weekStart) && !day.isAfter(today)) {
      thisWeek += h.focusMin * h.cycles;
    } else if (!day.isBefore(prevStart) && day.isBefore(weekStart)) {
      lastWeek += h.focusMin * h.cycles;
    }
  }
  if (lastWeek > 0) {
    final change = ((thisWeek - lastWeek) * 100 / lastWeek).round();
    out.add(Insight(
        InsightKind.trend,
        change == 0
            ? 'Same focus time as the week before.'
            : change > 0
                ? '$change% more focus than the week before.'
                : '${-change}% less focus than the week before.'));
  }

  // 5. Tip: the length the student finishes best, when one stands out.
  if (bestLength != null) {
    out.add(Insight(InsightKind.tip,
        'Tip: $bestLength suits you best. Try it next time.'));
  }
  return out;
}
