import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter/services.dart' show HapticFeedback;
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
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'main_tabs.dart';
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
      if (_lastWritten != null) HapticFeedback.vibrate(); // watched it finish
      // set() on fixed paths: safe even if both phones or a reload repeat it.
      saveHistory(_uid, widget.sessionId, s, completed: true)
          .catchError((Object e) => debugPrint('history not saved: $e'));
      if (s.status == 'active') {
        markCompleted(widget.sessionId)
            .catchError((Object e) => debugPrint('status not saved: $e'));
      }
      Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (_) => SummaryScreen(session: s, completed: true)));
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
    // Buzz on a real phase change only, not on the first tick after opening.
    // Uses the phone's touch-feedback setting; no permission needed.
    if (_lastWritten != null && wanted != _lastWritten) HapticFeedback.vibrate();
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
    final String hint;
    if (!_quickOn) {
      hint = 'Off · tap to allow preset messages';
    } else if (!partnerOn) {
      hint = 'Waiting for your partner to turn it on';
    } else {
      hint = 'On · one message every 10 seconds';
    }
    // Figma chip: small white pill with a thin border (greyed when disabled).
    final chip = OutlinedButton.styleFrom(
      minimumSize: const Size(0, 36),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      side: const BorderSide(color: AppColors.line, width: 1.5),
      foregroundColor: AppColors.ink,
      textStyle: AppText.bodySmall,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Quick messages', style: AppText.h3),
              Text(hint, style: AppText.caption.copyWith(color: AppColors.mutedOnLight)),
            ]),
          ),
          Switch(value: _quickOn, onChanged: _toggleQuick),
        ]),
        // Shown (greyed) while waiting for the partner, as in Figma frame 17.
        if (_quickOn) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final e in quickMessages.entries)
                OutlinedButton(
                  // Rebuilt every second by the ticker, so it re-enables after 10 s.
                  onPressed: canSend ? () => _send(e.key) : null,
                  style: chip,
                  child: Text(e.value),
                ),
            ],
          ),
        ],
      ],
    );
  }

  /// Figma frame 19. Nothing to undo here: history is already saved.
  void _showPartnerLeft() {
    final s = _session!;
    showFigmaDialog<void>(
      context,
      dismissible: false,
      icon: PhosphorIconsDuotone.userMinus,
      background: AppColors.lampSoft,
      color: AppColors.ink,
      title: 'Your partner left',
      body: 'They ended the session or lost their connection. You can finish '
          'here or find a new partner.',
      actions: (ctx) => [
        FilledButton(
            onPressed: () => findNewPartner(context, s),
            child: const Text('Find a new partner')),
        OutlinedButton(
            onPressed: () => goHome(context), child: const Text('Back to home')),
      ],
    );
  }

  /// Figma frame 18: "Keep studying" is the main button on purpose.
  Future<void> _confirmEnd() async {
    final ok = await showFigmaDialog<bool>(
      context,
      icon: PhosphorIconsDuotone.signOut,
      title: 'End session early?',
      body: 'Your partner will see that you left, and this session will count '
          'as ended early.',
      actions: (ctx) => [
        FilledButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep studying')),
        FilledButton(
            style: dangerSoftStyle,
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('End session')),
      ],
    );
    if (ok != true || !mounted) return;
    await _endEarly();
  }

  /// Shared by "End session" and "Report partner": record it as ended early,
  /// then show the "ended early" summary or the "report sent" screen.
  Future<void> _endEarly({bool reported = false}) async {
    _done = true;
    final s = _session;
    if (s != null) {
      await saveHistory(_uid, widget.sessionId, s, completed: false);
    }
    await endSession(widget.sessionId, _uid);
    if (!mounted) return;
    if (reported || s == null) {
      Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
              builder: (_) =>
                  reported ? const ReportSentScreen() : const MainTabs()),
          (_) => false);
    } else {
      Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (_) => SummaryScreen(session: s, completed: false)));
    }
  }

  // Display text for each stored reason (stored values stay unchanged).
  static const _reasonLabels = {
    'Inappropriate behaviour': 'Inappropriate behaviour',
    'Not studying': 'Not studying / disruptive',
    'Spam': 'Spam or advertising',
    'Other': 'Something else',
  };

  /// Figma frame 20 "Report partner" sheet. Returns the chosen reason.
  Future<String?> _pickReason() {
    String? picked;
    return showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: AppColors.paper,
      builder: (sheet) => StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Report your partner', style: AppText.h2),
              const SizedBox(height: 6),
              Text(
                  'Reports are anonymous. The session ends for you right away.',
                  style: AppText.bodySmall.copyWith(color: AppColors.mutedOnLight)),
              const SizedBox(height: 14),
              for (final r in reportReasons)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Semantics(
                    selected: picked == r,
                    button: true,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => setState(() => picked = r),
                      child: Ink(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: picked == r
                              ? AppColors.alertSoft
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: picked == r
                                  ? AppColors.alertText
                                  : AppColors.line,
                              width: 1.5),
                        ),
                        child: Row(children: [
                          PhosphorIcon(
                              picked == r
                                  ? PhosphorIconsDuotone.radioButton
                                  : PhosphorIconsDuotone.circle,
                              color: picked == r
                                  ? AppColors.alertText
                                  : AppColors.line),
                          const SizedBox(width: 12),
                          Text(_reasonLabels[r] ?? r, style: AppText.body),
                        ]),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              FilledButton(
                style: dangerSoftStyle,
                onPressed:
                    picked == null ? null : () => Navigator.pop(sheet, picked),
                child: const Text('Send report'),
              ),
              TextButton(
                  onPressed: () => Navigator.pop(sheet),
                  child: const Text('Cancel')),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _report() async {
    final s = _session;
    if (s == null) return;
    final reason = await _pickReason();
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
    await _endEarly(reported: true);
  }

  String _mmss(Duration d) {
    final secs = (d.inMilliseconds + 999) ~/ 1000; // round up: show 00:01 not 00:00
    return '${(secs ~/ 60).toString().padLeft(2, '0')}:'
        '${(secs % 60).toString().padLeft(2, '0')}';
  }

  /// Partner card: avatar, nickname (or "Anonymous student"), status chip,
  /// streak chip. Never shows an email or uid.
  Widget _partnerCard(SessionModel? s) {
    final partner = s?.partnerOf(_uid);
    final streak = s?.streaks[partner];
    final Widget status = switch (s?.states[partner]) {
      'studying' => const StatusChip.studying(),
      'break' => const StatusChip.onBreak(),
      null when s == null => const SizedBox.shrink(),
      _ => const StatusChip.ended(),
    };
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const IconTile.circle(PhosphorIconsDuotone.user, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Your partner', style: AppText.h3),
              Text(s?.names[partner] ?? 'Anonymous student',
                  style: AppText.caption.copyWith(color: AppColors.mutedOnLight)),
            ]),
          ),
          status,
        ]),
        if (streak != null) ...[
          const SizedBox(height: 10),
          StreakChip('Streak $streak day${streak == 1 ? '' : 's'}'),
        ],
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = _session, elapsed = _elapsed;
    var focus = true;
    var cycleText = '';
    var clock = '--:--';
    var progress = 0.0; // part of the current phase already done (ring)
    if (s != null && elapsed != null) {
      final phase = currentPhase(elapsed, s.focusMin, s.breakMin, s.cycles);
      focus = phase != Phase.rest;
      cycleText =
          'Cycle ${currentCycle(elapsed, s.focusMin, s.breakMin, s.cycles)} of ${s.cycles}';
      final left = remainingInPhase(elapsed, s.focusMin, s.breakMin, s.cycles);
      clock = _mmss(left);
      final phaseMs = (focus ? s.focusMin : s.breakMin) * 60000;
      progress = (1 - left.inMilliseconds / phaseMs).clamp(0.0, 1.0);
    }
    final ringColor = focus ? AppColors.ink : AppColors.successText;

    return PopScope(
      canPop: false, // leaving must go through "End session"
      child: Scaffold(
        body: SafeArea(
          child: Column(children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                children: [
                  Row(children: [
                    StatusChip(focus ? 'FOCUS' : 'BREAK',
                        color: ringColor,
                        background:
                            focus ? AppColors.lampSoft : AppColors.seaglassSoft),
                    const Spacer(),
                    Text(cycleText,
                        style: AppText.caption.copyWith(color: AppColors.mutedOnLight)),
                  ]),
                  const SizedBox(height: 12),
                  Center(
                    child: SizedBox.square(
                      dimension: 230,
                      child: Stack(fit: StackFit.expand, children: [
                        // The value changes once a second; animating each step
                        // over that second makes the ring glide, not jump.
                        TweenAnimationBuilder<double>(
                          tween: Tween(end: progress),
                          duration: const Duration(seconds: 1),
                          builder: (context, value, _) =>
                              CircularProgressIndicator(
                            value: value,
                            strokeWidth: 12,
                            strokeCap: StrokeCap.round,
                            color: ringColor,
                            backgroundColor:
                                focus ? AppColors.line : AppColors.seaglassSoft,
                          ),
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(clock, style: AppText.timer),
                            Text(focus ? 'Focus time' : 'Break time',
                                style:
                                    AppText.body.copyWith(color: AppColors.mutedOnLight)),
                          ],
                        ),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _partnerCard(s),
                  const SizedBox(height: 16),
                  _quickSection(s),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: Row(children: [
                Expanded(
                  flex: 3,
                  child: OutlinedButton(
                      onPressed: _confirmEnd, child: const Text('End session')),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                      style: dangerSoftStyle,
                      onPressed: _report,
                      child: const Text('Report')),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
