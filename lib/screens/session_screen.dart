import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/quick_messages.dart';
import '../models/report_model.dart';
import '../models/session_model.dart';
import '../services/history_logic.dart';
import '../services/history_service.dart';
import '../services/quick_logic.dart';
import '../services/report_service.dart';
import '../services/session_service.dart';
import '../services/settings_service.dart';
import '../services/timer_logic.dart';
import '../services/validators.dart';
import 'home_screen.dart';
import 'summary_screen.dart';

class SessionScreen extends StatefulWidget {
  final String sessionId;
  const SessionScreen({super.key, required this.sessionId});

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  final _uid = FirebaseAuth.instance.currentUser!.uid;
  final _subs = <StreamSubscription>[];
  Timer? _ticker;
  SessionModel? _session;
  Duration _offset = Duration.zero;
  String? _lastWritten; // my last written state, so we only write on change
  bool _done = false; // true once we are leaving this screen
  bool _quickOn = false; // FR5: off by default, every session
  int? _lastSentMs; // for the 10 s client-side rate limit
  int? _lastShownTs; // ts of the last partner message handled (shown or skipped)

  @override
  void initState() {
    super.initState();
    markPresence(widget.sessionId, _uid);
    // Start the FR5 switch from my "Allow quick messages" setting (off unless
    // set) and always publish it, so the partner's view matches mine, e.g.
    // after a page reload.
    quickDefault(_uid).catchError((Object e) {
      debugPrint('quick setting not read: $e');
      return false;
    }).then((on) {
      if (mounted) _toggleQuick(on);
    });
    // Account users share only their nickname; guests stay "Anonymous student".
    final user = FirebaseAuth.instance.currentUser;
    if (user != null &&
        !user.isAnonymous &&
        validateDisplayName(user.displayName) == null) {
      setMyName(widget.sessionId, _uid, user.displayName!.trim())
          .catchError((Object e) => debugPrint('name not saved: $e'));
    }
    // Share only my streak number; the partner never reads my history.
    myStreak(_uid)
        .then((n) => setMyStreak(widget.sessionId, _uid, n))
        .catchError((Object e) => debugPrint('streak not saved: $e'));
    _subs.add(watchSession(widget.sessionId).listen((s) {
      setState(() => _session = s);
      _check();
      _checkQuick(s);
    }));
    _subs.add(serverOffset().listen((o) => setState(() => _offset = o)));
    // The ticker only refreshes the UI and re-checks; it never writes by itself.
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {});
      _check();
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }

  /// Time since the session started, on the server's clock. Null until known.
  Duration? get _elapsed {
    final start = _session?.startedAt;
    if (start == null) return null;
    return DateTime.now().add(_offset).difference(start);
  }

  void _check() {
    final s = _session, elapsed = _elapsed;
    if (_done || s == null || elapsed == null) return;
    final phase = currentPhase(elapsed, s.focusMin, s.breakMin, s.cycles);

    // Finished wins over "partner left": both phones finish at the same moment.
    if (phase == Phase.finished) {
      _done = true;
      // set() on fixed paths: safe even if both phones or a reload repeat it.
      saveHistory(_uid, widget.sessionId, s, completed: true)
          .catchError((Object e) => debugPrint('history not saved: $e'));
      if (s.status == 'active') {
        markCompleted(widget.sessionId)
            .catchError((Object e) => debugPrint('status not saved: $e'));
      }
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => const SummaryScreen()));
      return;
    }

    final partnerState = s.states[s.partnerOf(_uid)];
    // "completed" is a normal finish, never "partner left".
    if (shouldSaveEndedEarly(s.status, partnerState)) {
      _done = true;
      // Same fixed-path set(): written once even if the screen rebuilds.
      saveHistory(_uid, widget.sessionId, s, completed: false)
          .catchError((Object e) => debugPrint('history not saved: $e'));
      _showPartnerLeft();
      return;
    }

    // Write my state only when the phase changed.
    final wanted = phase == Phase.focus ? 'studying' : 'break';
    if (wanted != _lastWritten && s.states[_uid] != wanted) {
      setMyState(widget.sessionId, _uid, wanted);
    }
    _lastWritten = wanted;
  }

  /// FR5: show the partner's newest quick message once, for 4 seconds.
  void _checkQuick(SessionModel s) {
    final msg = s.quick[s.partnerOf(_uid)];
    if (msg == null) return;
    final text = quickMessages[msg.code]; // null for a code not in the list
    if (text != null && shouldShowMessage(_quickOn, msg.ts, _lastShownTs)) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(
            content: Text('Partner: $text'),
            duration: const Duration(seconds: 4)));
    }
    // Also mark messages that arrived while I had it off, so they never pop up later.
    if (_lastShownTs == null || msg.ts > _lastShownTs!) _lastShownTs = msg.ts;
  }

  void _toggleQuick(bool on) {
    setState(() => _quickOn = on);
    setQuickEnabled(widget.sessionId, _uid, on)
        .catchError((Object e) => debugPrint('quick flag not saved: $e'));
  }

  void _send(String code) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final partnerOn = _session?.quickEnabled[_session?.partnerOf(_uid)] == true;
    if (!canSendQuick(_quickOn, partnerOn, _lastSentMs, now)) return;
    setState(() => _lastSentMs = now);
    sendQuick(widget.sessionId, _uid, code)
        .catchError((Object e) => debugPrint('quick not sent: $e'));
  }

  /// Small opt-in switch; the buttons appear only when both users have it on.
  Widget _quickSection(SessionModel? s) {
    final partnerOn = s?.quickEnabled[s.partnerOf(_uid)] == true;
    final canSend = canSendQuick(
        _quickOn, partnerOn, _lastSentMs, DateTime.now().millisecondsSinceEpoch);
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Quick messages'),
            Switch(value: _quickOn, onChanged: _toggleQuick),
          ],
        ),
        if (_quickOn && !partnerOn)
          const Text('Available when your partner turns it on too',
              style: TextStyle(fontSize: 12)),
        if (_quickOn && partnerOn)
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            children: [
              for (final e in quickMessages.entries)
                OutlinedButton(
                  // Rebuilt every second by the ticker, so it re-enables after 10 s.
                  onPressed: canSend ? () => _send(e.key) : null,
                  style: OutlinedButton.styleFrom(
                      visualDensity: VisualDensity.compact),
                  child: Text(e.value, style: const TextStyle(fontSize: 12)),
                ),
            ],
          ),
      ],
    );
  }

  void _showPartnerLeft() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('Your partner left'),
        actions: [
          TextButton(
            onPressed: () => goHome(context),
            child: const Text('Back to home'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmEnd() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('End session?'),
        content: const Text('Your partner will be told you left.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep studying')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('End')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await _endEarly();
  }

  /// Shared by "End session" and "Report partner": record it as ended early.
  Future<void> _endEarly() async {
    _done = true;
    final s = _session;
    if (s != null) {
      await saveHistory(_uid, widget.sessionId, s, completed: false);
    }
    await endSession(widget.sessionId, _uid);
    if (mounted) goHome(context);
  }

  Future<void> _report() async {
    final s = _session;
    if (s == null) return;
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => SimpleDialog(
        title: const Text('Report partner'),
        children: [
          for (final r in reportReasons)
            SimpleDialogOption(
                onPressed: () => Navigator.pop(context, r), child: Text(r)),
        ],
      ),
    );
    if (reason == null || !mounted) return;
    try {
      await submitReport(ReportModel(
        sessionId: widget.sessionId,
        reporterUid: _uid,
        reportedUid: s.partnerOf(_uid) ?? '',
        reason: reason,
      ));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
      return; // stay in the session if the report failed
    }
    await _endEarly();
  }

  String _mmss(Duration d) {
    final secs = (d.inMilliseconds + 999) ~/ 1000; // round up: show 00:01 not 00:00
    return '${(secs ~/ 60).toString().padLeft(2, '0')}:'
        '${(secs % 60).toString().padLeft(2, '0')}';
  }

  String _partnerText(SessionModel s) {
    final String status;
    switch (s.states[s.partnerOf(_uid)]) {
      case 'studying':
        status = 'Studying';
      case 'break':
        status = 'On break';
      default:
        status = 'Left';
    }
    final streak = s.streaks[s.partnerOf(_uid)];
    if (streak == null) return status;
    return '$status, streak $streak day${streak == 1 ? '' : 's'}';
  }

  @override
  Widget build(BuildContext context) {
    final s = _session, elapsed = _elapsed;
    var phaseText = 'Starting...';
    var cycleText = '';
    var clock = '--:--';
    if (s != null && elapsed != null) {
      final phase = currentPhase(elapsed, s.focusMin, s.breakMin, s.cycles);
      phaseText = phase == Phase.focus ? 'Focus' : 'Break';
      cycleText =
          'Cycle ${currentCycle(elapsed, s.focusMin, s.breakMin, s.cycles)} of ${s.cycles}';
      clock = _mmss(remainingInPhase(elapsed, s.focusMin, s.breakMin, s.cycles));
    }

    return PopScope(
      canPop: false, // leaving must go through "End session"
      child: Scaffold(
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16), // scrolls on small phones
            child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(phaseText, style: const TextStyle(fontSize: 28)),
              Text(cycleText),
              Text(clock,
                  style: const TextStyle(
                      fontSize: 72, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Text(
                  s == null
                      ? 'Partner: ...'
                      : '${s.names[s.partnerOf(_uid)] ?? 'Anonymous student'}: '
                          '${_partnerText(s)}',
                  style: const TextStyle(fontSize: 20)),
              const SizedBox(height: 16),
              _quickSection(s),
              const SizedBox(height: 16),
              ElevatedButton(
                  onPressed: _confirmEnd, child: const Text('End session')),
              TextButton(
                  onPressed: _report, child: const Text('Report partner')),
            ],
            ),
          ),
        ),
      ),
    );
  }
}
