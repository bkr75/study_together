import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/report_model.dart';
import '../models/session_model.dart';
import '../services/breath_logic.dart';
import '../services/glow_logic.dart';
import '../services/hall_logic.dart';
import '../services/hall_service.dart';
import '../services/history_service.dart';
import '../services/keep_awake.dart';
import '../services/lit_service.dart';
import '../services/motion_settings.dart';
import '../services/report_service.dart';
import '../services/session_service.dart';
import '../services/timer_logic.dart';
import '../services/validators.dart';
import '../theme/app_haptics.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import '../widgets/breathe_together.dart';
import '../widgets/lamp.dart';
import '../widgets/ui.dart';
import 'hall_summary_screen.dart';
import 'home_screen.dart' show goHome;
import 'main_tabs.dart';
import 'summary_screen.dart' show ReportSentScreen;

/// The running study hall (ink): the same synchronized timer as a two-person
/// session (derived from the server clock), with one lamp per student. Unlike
/// a two-person session it carries on when someone leaves: only that student's
/// lamp goes out. No quick messages, thank-yous or flame here, on purpose:
/// three students, one quiet room.
class HallScreen extends StatefulWidget {
  final String sessionId;
  const HallScreen({super.key, required this.sessionId});

  @override
  State<HallScreen> createState() => _HallScreenState();
}

class _HallScreenState extends State<HallScreen> {
  final _uid = FirebaseAuth.instance.currentUser!.uid;
  final _subs = <StreamSubscription>[];
  Timer? _ticker;
  Timer? _ignitionTick; // UI only: exact 3-2-1 steps
  SessionModel? _session;
  Duration _offset = Duration.zero;
  String? _lastWritten; // my last written state, so we only write on change
  bool _done = false; // true once we are leaving this screen
  bool _ignitedBuzz = false;

  @override
  void initState() {
    super.initState();
    markPresence(widget.sessionId, _uid); // a crashed app shows as "ended"
    markLit(_uid).catchError((Object e) => debugPrint('lit not saved: $e'));
    keepScreenOn(true); // the screen must not lock while the hall runs
    // Account users share only their nickname; guests are "Student N".
    final user = FirebaseAuth.instance.currentUser;
    if (user != null &&
        !user.isAnonymous &&
        validateDisplayName(user.displayName) == null) {
      setMyName(widget.sessionId, _uid, user.displayName!.trim())
          .catchError((Object e) => debugPrint('name not saved: $e'));
    }
    _subs.add(watchSession(widget.sessionId).listen((s) {
      setState(() => _session = s);
      _check();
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
    keepScreenOn(false);
    clearLit(_uid).catchError((Object e) => debugPrint('lit not cleared: $e'));
    _ticker?.cancel();
    _ignitionTick?.cancel();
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

    if (phase == Phase.finished) {
      _done = true;
      if (_lastWritten != null) AppHaptics.phaseChange();
      // set() on fixed paths: safe even if every phone repeats it.
      saveHistory(_uid, widget.sessionId, s, completed: true)
          .catchError((Object e) => debugPrint('history not saved: $e'));
      if (s.status == 'active') {
        markCompleted(widget.sessionId)
            .catchError((Object e) => debugPrint('status not saved: $e'));
      }
      Navigator.pushReplacement(
          context,
          inkRoute(HallSummaryScreen(
              session: s, myUid: _uid, completed: true)));
      return;
    }

    // Everyone else left: nobody to study beside any more.
    if (hallEmptyForMe(s.members, s.states, _uid)) {
      _done = true;
      saveHistory(_uid, widget.sessionId, s, completed: false)
          .catchError((Object e) => debugPrint('history not saved: $e'));
      _showEmpty(s);
      return;
    }

    // Write my state only when the phase changed.
    final wanted = phase == Phase.focus ? 'studying' : 'break';
    if (_lastWritten != null && wanted != _lastWritten) AppHaptics.phaseChange();
    if (wanted != _lastWritten && s.states[_uid] != wanted) {
      setMyState(widget.sessionId, _uid, wanted);
    }
    _lastWritten = wanted;
  }

  void _showEmpty(SessionModel s) {
    showFigmaDialog<void>(
      context,
      dismissible: false,
      icon: AppIcons.partnerLeft,
      background: AppColors.seaglassSoft,
      title: 'The other lamps went out. Yours is still lit.',
      body: 'Everyone else left or lost their connection. You can join '
          'another hall or go back home.',
      actions: (ctx) => [
        FilledButton(
            onPressed: () => findNewHall(context, s),
            child: const Text('Join another hall')),
        OutlinedButton(
            onPressed: () => goHome(context),
            child: const Text('Back to home')),
      ],
    );
  }

  /// Leaving is one tap on a quiet button, with one question first. The
  /// others carry on; my lamp goes out for them.
  Future<void> _confirmLeave() async {
    final ok = await showFigmaDialog<bool>(
      context,
      icon: AppIcons.endSession,
      title: 'Leave the hall?',
      body: 'The others keep studying and will see your lamp go out. This '
          'session will count as ended early for you.',
      actions: (ctx) => [
        FilledButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep studying')),
        TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Leave')),
      ],
    );
    if (ok != true || !mounted) return;
    await _leave();
  }

  Future<void> _leave({bool reported = false}) async {
    _done = true;
    final s = _session;
    if (s != null) {
      await saveHistory(_uid, widget.sessionId, s, completed: false);
    }
    await leaveHall(widget.sessionId, _uid);
    if (!mounted) return;
    if (reported || s == null) {
      Navigator.pushAndRemoveUntil(
          context,
          reported
              ? inkRoute(const ReportSentScreen())
              : MaterialPageRoute(builder: (_) => const MainTabs()),
          (_) => false);
    } else {
      Navigator.pushReplacement(
          context,
          inkRoute(HallSummaryScreen(
              session: s, myUid: _uid, completed: false)));
    }
  }

  /// "Report a problem": first WHO (one of the others), then why. Returns
  /// (uid, reason) or null.
  Future<(String, String)?> _pickReport(SessionModel s) {
    String? who, why;
    final others = [for (final m in s.members) if (m != _uid) m];
    return showModalBottomSheet<(String, String)>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheet) => StatefulBuilder(
        builder: (context, setState) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Report a problem', style: AppText.h2),
              const SizedBox(height: 6),
              Text('Reports are anonymous. You leave the hall right away.',
                  style: AppText.bodySmall.copyWith(color: mutedOf(context))),
              const SizedBox(height: 14),
              const SectionLabel('Who?'),
              for (final m in others)
                _PickRow(
                    label: hallLabel(s.members, s.names, m),
                    picked: who == m,
                    onTap: () => setState(() => who = m)),
              const SectionLabel('Why?'),
              for (final r in reportReasons)
                _PickRow(
                    label: r,
                    picked: why == r,
                    onTap: () => setState(() => why = r)),
              const SizedBox(height: 8),
              FilledButton(
                style: dangerStyle,
                onPressed: who == null || why == null
                    ? null
                    : () => Navigator.pop(sheet, (who!, why!)),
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
    final picked = await _pickReport(s);
    if (picked == null || !mounted) return;
    try {
      await submitReport(ReportModel(
        sessionId: widget.sessionId,
        reporterUid: _uid,
        reportedUid: picked.$1,
        reason: picked.$2,
      ));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
      return; // stay in the hall if the report failed
    }
    await _leave(reported: true);
  }

  String _mmss(Duration d) {
    final secs = (d.inMilliseconds + 999) ~/ 1000;
    return '${(secs ~/ 60).toString().padLeft(2, '0')}:'
        '${(secs % 60).toString().padLeft(2, '0')}';
  }

  /// During the 3-2-1, rebuild exactly at the next whole second of elapsed
  /// time, so every lamp lights on the same frame. UI only, never writes.
  void _scheduleIgnitionTick(Duration elapsed) {
    _ignitionTick?.cancel();
    final ms = elapsed.inMilliseconds;
    final wait = ms < 0 ? -ms : 1000 - ms % 1000;
    _ignitionTick = Timer(Duration(milliseconds: wait), () {
      if (!mounted) return;
      setState(() {});
      final e = _elapsed;
      if (!_ignitedBuzz && e != null && ignitionPhase(e) == null) {
        _ignitedBuzz = true;
        AppHaptics.phaseChange();
      }
    });
  }

  /// One lamp per student: mine follows my own phase, the others show what
  /// they wrote. Names are nicknames or "Student N", never an email or uid.
  Widget _lamps(SessionModel s, {required String? myState, int? ignition}) {
    final size = MediaQuery.sizeOf(context).width < 340 ? 64.0 : 80.0;
    return Breathing(
      builder: (context, breath) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Me first, then the others: every phone shows "You" on the left.
          for (final m in [_uid, ...s.members.where((x) => x != _uid)])
            Expanded(
              child: LampWidget(
                state: m == _uid
                    ? myState
                    : (ignition != null && s.states[m] != 'ended'
                        ? 'off' // dark until every lamp lights on the same frame
                        : s.states[m]),
                isMine: m == _uid,
                label: m == _uid ? 'You' : hallLabel(s.members, s.names, m),
                size: size,
                twoLineLabel: true,
                breath: breath,
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = _session, elapsed = _elapsed;
    var focus = true;
    var cycleText = '';
    var clock = '--:--';
    var progress = 0.0;
    var left = Duration.zero;
    int? ignition;
    DateTime? breakStart;
    if (s != null && elapsed != null) {
      final inBreak = timeIntoBreak(elapsed, s.focusMin, s.breakMin, s.cycles);
      if (inBreak != null) breakStart = DateTime.now().subtract(inBreak);
      final phase = currentPhase(elapsed, s.focusMin, s.breakMin, s.cycles);
      focus = phase != Phase.rest;
      cycleText =
          'Cycle ${currentCycle(elapsed, s.focusMin, s.breakMin, s.cycles)} of ${s.cycles}';
      left = remainingInPhase(elapsed, s.focusMin, s.breakMin, s.cycles);
      clock = _mmss(left);
      final phaseMs = (focus ? s.focusMin : s.breakMin) * 60000;
      progress = (1 - left.inMilliseconds / phaseMs).clamp(0.0, 1.0);
      ignition = ignitionPhase(elapsed);
      if (ignition != null) _scheduleIgnitionTick(elapsed);
    }
    final String? myState = s == null || elapsed == null
        ? null
        : (ignition != null ? 'off' : (focus ? 'studying' : 'break'));
    final phaseColor = focus ? AppColors.lamp : AppColors.mutedOnDark;
    final here = s == null ? 0 : hallOthersHere(s.members, s.states, _uid);

    return PopScope(
      canPop: false, // leaving must go through "Leave"
      child: Scaffold(
        body: SafeArea(
          child: Column(children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                children: [
                  Row(children: [
                    StatusChip(focus ? 'FOCUS' : 'BREAK',
                        tone: focus ? ChipTone.lamp : ChipTone.muted),
                    const Spacer(),
                    Text(cycleText,
                        style:
                            AppText.caption.copyWith(color: mutedOf(context))),
                  ]),
                  const SizedBox(height: 24),
                  Text(focus ? 'Focus time' : 'Break time',
                      textAlign: TextAlign.center,
                      style: AppText.h2.copyWith(color: mutedOf(context))),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(clock, style: AppText.timer),
                  ),
                  const SizedBox(height: 8),
                  if (s != null && elapsed != null)
                    CycleDots(
                        cycleDots(elapsed, s.focusMin, s.breakMin, s.cycles)),
                  const SizedBox(height: 24),
                  if (s != null)
                    SizedBox(
                      height: 170,
                      child: Stack(alignment: Alignment.center, children: [
                        Align(
                            alignment: Alignment.bottomCenter,
                            child:
                                _lamps(s, myState: myState, ignition: ignition)),
                        if (ignition != null)
                          Semantics(
                            liveRegion: true,
                            label: 'Lighting the lamps, $ignition',
                            excludeSemantics: true,
                            child: Text('$ignition',
                                style: AppText.title
                                    .copyWith(color: AppColors.lamp)),
                          ),
                      ]),
                    ),
                  const SizedBox(height: 14),
                  Text(
                      s == null
                          ? ''
                          : (here == 0
                              ? 'The other lamps are out'
                              : '$here other${here == 1 ? '' : 's'} studying with you'),
                      textAlign: TextAlign.center,
                      style: AppText.caption.copyWith(color: mutedOf(context))),
                  const SizedBox(height: 16),
                  TweenAnimationBuilder<double>(
                    tween: Tween(end: progress),
                    duration: animationsOn(context)
                        ? const Duration(seconds: 1)
                        : Duration.zero,
                    builder: (context, value, _) => LinearProgressIndicator(
                      value: value,
                      minHeight: 4,
                      color: phaseColor,
                      borderRadius: BorderRadius.circular(2),
                      semanticsLabel:
                          '${_mmss(left)} remaining, $here others studying',
                      semanticsValue: '${(value * 100).round()} percent',
                    ),
                  ),
                  if (breakStart != null) ...[
                    const SizedBox(height: 24),
                    BreatheTogether(breakStart: breakStart),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: Row(children: [
                Expanded(
                  child: TextButton(
                      onPressed: _confirmLeave,
                      child: const Text('Leave the hall')),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextButton(
                      style: TextButton.styleFrom(
                          foregroundColor: AppColors.mutedOnDark),
                      onPressed: _report,
                      child: const Text('Report a problem')),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

/// A choice row of the report sheet (radio icon + text, 48 dp tall).
class _PickRow extends StatelessWidget {
  final String label;
  final bool picked;
  final VoidCallback onTap;
  const _PickRow(
      {required this.label, required this.picked, required this.onTap});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Semantics(
          selected: picked,
          button: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Ink(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: picked
                  ? BoxDecoration(
                      color: AppColors.alertSoft,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.alert, width: 1.5))
                  : cardDecoration(context),
              child: Row(children: [
                PhosphorIcon(picked ? AppIcons.radioOn : AppIcons.radioOff,
                    color: picked ? AppColors.alert : mutedOf(context)),
                const SizedBox(width: 12),
                Text(label, style: AppText.body),
              ]),
            ),
          ),
        ),
      );
}
