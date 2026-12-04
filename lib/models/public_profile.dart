import '../services/friends_logic.dart';

/// profiles/{uid}: what other students may see (Phase 11). Plain Dart.
/// Bad or missing values become 0 / '' instead of a crash, because another
/// student's data is read here.
class PublicProfile {
  final String uid;
  final String name;
  final String code;
  final bool public; // listed in Everyone
  final int sinceMs; // account created
  final int streak; // as published; use streakNow() to show it
  final int rests;
  final String lastDay;
  final String day; // the day the numbers were computed
  final int best;
  final int sessions;
  final int completed;
  final int focusMin;
  final int finishPct;
  final List<int> last7;
  final int badges;

  const PublicProfile({
    required this.uid,
    required this.name,
    this.code = '',
    this.public = false,
    this.sinceMs = 0,
    this.streak = 0,
    this.rests = 0,
    this.lastDay = '',
    this.day = '',
    this.best = 0,
    this.sessions = 0,
    this.completed = 0,
    this.focusMin = 0,
    this.finishPct = 0,
    this.last7 = const [0, 0, 0, 0, 0, 0, 0],
    this.badges = 0,
  });

  static int _int(Object? v) => v is num ? v.toInt() : 0;
  static String _str(Object? v) => v is String ? v : '';

  factory PublicProfile.fromMap(String uid, Map data) {
    // A 7-item array comes back as a List, but a Map if some items are missing.
    final raw = data['last7'];
    final last7 = List.filled(7, 0);
    for (var i = 0; i < 7; i++) {
      last7[i] = _int(raw is List
          ? (i < raw.length ? raw[i] : null)
          : raw is Map
              ? raw['$i'] ?? raw[i]
              : null);
    }
    return PublicProfile(
      uid: uid,
      name: _str(data['name']),
      code: _str(data['code']),
      public: data['public'] == true,
      sinceMs: _int(data['since']),
      streak: _int(data['streak']),
      rests: _int(data['rests']),
      lastDay: _str(data['lastDay']),
      day: _str(data['day']),
      best: _int(data['best']),
      sessions: _int(data['sessions']),
      completed: _int(data['completed']),
      focusMin: _int(data['focusMin']),
      finishPct: _int(data['finishPct']),
      last7: last7,
      badges: _int(data['badges']),
    );
  }

  int streakNow(DateTime today) => streakAsOf(
      streak: streak, rests: rests, lastDay: lastDay, day: day, today: today);

  List<int> last7Now(DateTime today) => last7AsOf(last7, day, today);
}
