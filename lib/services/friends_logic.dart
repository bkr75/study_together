// PURE Dart: no Firebase. The Friends page (Phase 11, approved by the
// supervisor on 4 Dec 2026): friend codes, the public summary of a student
// (never the history itself), status, the Everyone order, invite expiry.
import 'dart:math';
import '../models/history_entry.dart';
import 'badge_logic.dart';
import 'history_logic.dart';
import 'lit_logic.dart';
import 'streak_logic.dart';

// ---- Friend codes ----------------------------------------------------------

/// No 0/O, 1/I/L: a code read aloud or copied by hand cannot be mistyped
/// into another one. 31^6 = 887 million codes.
const codeAlphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
const codeLength = 6;

String makeFriendCode(Random random) => String.fromCharCodes([
      for (var i = 0; i < codeLength; i++)
        codeAlphabet.codeUnitAt(random.nextInt(codeAlphabet.length)),
    ]);

/// What the student typed -> the stored code, or null if it cannot be one.
/// Spaces and dashes are ignored and lower case is accepted ("4k7-qxp").
String? normalizeFriendCode(String input) {
  final c = input.toUpperCase().replaceAll(RegExp(r'[\s-]'), '');
  if (c.length != codeLength) return null;
  for (final ch in c.split('')) {
    if (!codeAlphabet.contains(ch)) return null;
  }
  return c;
}

/// "4K7QXP" -> "4K7 QXP" (easier to read out).
String formatFriendCode(String code) => code.length == codeLength
    ? '${code.substring(0, 3)} ${code.substring(3)}'
    : code;

// ---- Public summary ----------------------------------------------------------

/// The numbers other students may see, computed from MY history on my phone.
/// The history itself stays private (users/{uid} is owner-only).
Map<String, Object> publicStats(List<HistoryEntry> history, DateTime now) {
  final done = history.where((h) => h.completed).toList();
  final days = [for (final h in done) h.startedAt];
  final live = liveStreak(days, now);
  String lastDay = '';
  for (final d in days) {
    final k = dateKey(d);
    if (k.compareTo(lastDay) > 0) lastDay = k; // keys sort like dates
  }
  return {
    'streak': live.days,
    'rests': live.restsLeft,
    'lastDay': lastDay, // '' = never completed a session
    'best': longestStreak(days),
    'sessions': history.length,
    'completed': done.length,
    'focusMin': focusedMinutes(history),
    'finishPct': finishedPercent(history),
    'last7': lastDays(history, now, 7),
    'day': dateKey(now), // the day these numbers were computed
    'badges': earnedBadges(history).length,
  };
}

/// Focus minutes of the last [n] days, oldest first, the last one is today.
/// Same rule as Journey: completed sessions, on the day they started.
List<int> lastDays(List<HistoryEntry> history, DateTime now, int n) {
  final l = now.toLocal();
  final keys = [
    for (var i = n - 1; i >= 0; i--) dateKey(DateTime(l.year, l.month, l.day - i)),
  ];
  final index = {for (final (i, k) in keys.indexed) k: i};
  final minutes = List.filled(n, 0);
  for (final h in history.where((h) => h.completed)) {
    final i = index[dateKey(h.startedAt)];
    if (i != null) minutes[i] += h.focusMin * h.cycles;
  }
  return minutes;
}

DateTime _parseKey(String key) {
  final p = key.split('-').map(int.parse).toList();
  return DateTime(p[0], p[1], p[2]);
}

/// Calendar days from the day [key] to [today] (0 = same day). A bad key
/// counts as "very long ago".
int daysSince(String key, DateTime today) {
  try {
    final a = _parseKey(key);
    final b = DateTime(today.year, today.month, today.day);
    // Rounded: a daylight-saving day is 23 or 25 hours long.
    return (b.difference(a).inHours / 24).round();
  } catch (_) {
    return 1 << 20;
  }
}

/// The streak as it is TODAY for someone else looking at it. The owner
/// published [streak] on [day]; if they have not studied since, each day
/// without a session spends one of the [rests] rest nights (same rule as
/// liveStreak), and the streak is lost when none is left. Today itself is
/// never "missed".
int streakAsOf({
  required int streak,
  required int rests,
  required String lastDay,
  required String day,
  required DateTime today,
}) {
  if (streak <= 0 || lastDay.isEmpty) return 0;
  final passed = daysSince(day, today); // days after the publish day
  if (passed <= 0) return streak;
  // Missed = the publish day (if nothing was done on it) and every full day
  // after it, up to yesterday.
  final missed = passed - (lastDay == day ? 1 : 0);
  return missed <= rests ? streak : 0;
}

/// Last-7-days bars moved forward to today: days after [day] had no
/// session (or the owner would have republished), so they are 0.
List<int> last7AsOf(List<int> last7, String day, DateTime today) {
  final d = daysSince(day, today);
  if (d <= 0) return last7;
  if (d >= last7.length) return List.filled(last7.length, 0);
  return [...last7.sublist(d), ...List.filled(d, 0)];
}

// ---- Status and order ------------------------------------------------------

enum Presence { studying, online, offline }

/// Studying = their lamp is lit in a session (lit/{uid}); online = the app
/// is open (online/{uid}); otherwise offline. Leftover or future times are
/// ignored, as in litCount.
Presence presenceOf(
    String uid, Map<Object?, Object?>? lit, Map<Object?, Object?>? online, int nowMs) {
  if (litCount({uid: lit?[uid]}, nowMs) == 1) return Presence.studying;
  if (litCount({uid: online?[uid]}, nowMs) == 1) return Presence.online;
  return Presence.offline;
}

String presenceLabel(Presence p) => switch (p) {
      Presence.studying => 'Studying now',
      Presence.online => 'Online',
      Presence.offline => 'Offline',
    };

/// Everyone list: studying first, then online, then the longest streak,
/// then by name (so the order is stable).
int compareStudents(
    ({Presence presence, int streak, String name}) a,
    ({Presence presence, int streak, String name}) b) {
  final p = a.presence.index.compareTo(b.presence.index);
  if (p != 0) return p;
  final s = b.streak.compareTo(a.streak);
  if (s != 0) return s;
  return a.name.toLowerCase().compareTo(b.name.toLowerCase());
}

// ---- Buddy streak (Phase 11.1) ---------------------------------------------------

/// Days in a row on which I COMPLETED a session together with [partner],
/// counted back from today (or from yesterday, because today without a
/// session yet is not missed). Stricter than my own streak: no rest nights,
/// a day apart breaks it. Computed from MY history only.
int buddyStreak(List<HistoryEntry> history, String partner, DateTime now) {
  final days = {
    for (final h in history)
      if (h.completed && h.partner == partner) dateKey(h.startedAt),
  };
  final l = now.toLocal();
  var d = DateTime(l.year, l.month, l.day);
  if (!days.contains(dateKey(d))) d = DateTime(d.year, d.month, d.day - 1);
  var n = 0;
  while (days.contains(dateKey(d))) {
    n++;
    d = DateTime(d.year, d.month, d.day - 1);
  }
  return n;
}

/// How many sessions (finished or not) I had with [partner].
int sessionsWith(List<HistoryEntry> history, String partner) =>
    history.where((h) => h.partner == partner).length;

/// "3 days together", "Studied together twice", or null if never.
String? togetherLabel(List<HistoryEntry> history, String partner, DateTime now) {
  final streak = buddyStreak(history, partner, now);
  if (streak >= 2) return '$streak days together';
  final n = sessionsWith(history, partner);
  if (n == 0) return null;
  return n == 1 ? 'Studied together once' : 'Studied together $n times';
}

// ---- Study again (Phase 12.1) ----------------------------------------------------

/// What the "Study again?" card on Summary shows after a session with someone.
enum StudyAgain {
  hidden, // nothing to offer
  canAsk, // "Add Sara as a friend"
  sent, // my request is waiting
  theyAsked, // they asked me first: one tap accepts
  friends, // already friends
}

/// The card appears only after a FULL session with a partner who has a
/// nickname (account users only; guests cannot use the Friends page) and only
/// if I have one too. Reported sessions never reach Summary, so a reported
/// student is never offered.
StudyAgain studyAgainState({
  required bool completed,
  required String? partnerName,
  required String? myName,
  required bool alreadyFriends,
  required bool theyAsked,
  required bool sent,
}) {
  if (!completed || partnerName == null || myName == null) {
    return StudyAgain.hidden;
  }
  if (alreadyFriends) return StudyAgain.friends;
  if (theyAsked) return StudyAgain.theyAsked;
  if (sent) return StudyAgain.sent;
  return StudyAgain.canAsk;
}

// ---- Invites -----------------------------------------------------------------

/// An invite to study lasts two minutes; after that it is ignored.
const inviteTtl = Duration(minutes: 2);

/// True while an invite sent at [atMs] (server time) can still be accepted.
/// A minute of clock difference into the future is tolerated.
bool inviteLive(int atMs, int nowMs) {
  final age = nowMs - atMs;
  return age >= -60000 && age < inviteTtl.inMilliseconds;
}
