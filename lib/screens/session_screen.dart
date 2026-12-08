import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../theme/app_icons.dart';
import '../theme/app_haptics.dart';
import '../models/quick_messages.dart';
import '../models/report_model.dart';
import '../models/session_extras.dart';
import '../models/session_model.dart';
import '../services/flame_logic.dart';
import '../services/glow_logic.dart';
import '../services/history_logic.dart';
import '../services/history_service.dart';
import '../services/keep_awake.dart';
import '../services/lit_service.dart';
import '../services/motion_settings.dart';
import '../services/quick_logic.dart';
import '../services/report_service.dart';
import '../services/session_service.dart';
import '../services/settings_service.dart';
import '../services/breath_logic.dart';
import '../services/timer_logic.dart';
import '../services/weather_logic.dart';
import '../services/validators.dart';
import '../theme/app_theme.dart';
import '../widgets/breathe_together.dart';
import '../widgets/desk_scene.dart';
import '../widgets/lamp.dart';
import '../widgets/ui.dart';
import 'main_tabs.dart';
import 'home_screen.dart';
import 'summary_screen.dart';

class SessionScreen extends StatefulWidget {
  final String sessionId;
  final String? intent; // chosen on Home (optional), written once below
  const SessionScreen({super.key, required this.sessionId, this.intent});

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
  bool _partnerLeft = false; // UI only: puts the partner's lamp out
  Timer? _ignitionTick; // UI only: exact 3-2-1 steps
  bool _ignitedBuzz = false; // UI only: the "lamps lit" haptic fired
  // Shared flame (DESIGN.md 17).
  late final AppLifecycleListener _life;
  DateTime? _awayAt; // when I left the app during focus; null = here
  int _myAway = 0; // my absences that counted (> 10 s)
  DateTime? _steadySince; // server time the flame last steadied
  bool _partnerWasFlickering = false;
  // Calm session (DESIGN.md 19): controls visible until 5 s after a touch.
  bool _touched = true;
  Timer? _calmTimer;

  @override
  void initState() {
    super.initState();
    markPresence(widget.sessionId, _uid);
    // Lamps lit now (DESIGN.md 25): I count as studying while I am here.
    markLit(_uid).catchError((Object e) => debugPrint('lit not saved: $e'));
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
    // What I am working on (DESIGN.md 16). Write-once in the rules, so a
    // second attempt (e.g. after a reload) is simply refused.
    final intent = widget.intent;
    if (isIntent(intent)) {
      setMyIntent(widget.sessionId, _uid, intent!)
          .catchError((Object e) => debugPrint('intent not saved: $e'));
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
    // Leaving the app (another app, home screen, locked phone, hidden tab).
    _life = AppLifecycleListener(onHide: _left, onShow: _back);
    keepScreenOn(true); // a locked phone would count as "away"
    _wake(); // controls start visible, then calm down after 5 s
    // The ticker only refreshes the UI and re-checks; it never writes by itself.
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {});
      _check();
    });
  }

  DateTime get _serverNow => DateTime.now().add(_offset);

  /// I left the app. During focus (after the 3-2-1) this is written at once
  /// with the server time; my partner's phone only shows it after the grace
  /// period (flame_logic.shownState), so a quick glance is never seen.
  void _left() {
    final s = _session, elapsed = _elapsed;
    if (_done || s == null || elapsed == null || _awayAt != null) return;
    final phase = currentPhase(elapsed, s.focusMin, s.breakMin, s.cycles);
    if (!shouldMarkAway(phase, igniting: ignitionPhase(elapsed) != null)) {
      return;
    }
    _awayAt = DateTime.now();
    setAway(widget.sessionId, _uid)
        .catchError((Object e) => debugPrint('away not saved: $e'));
  }

  /// I came back: my lamp is lit again at once. An absence longer than the
  /// grace counts (it flickered for my partner) and I am told so, gently.
  void _back() {
    final since = _awayAt;
    if (since == null) return;
    _awayAt = null;
    if (countsAsAway(DateTime.now().difference(since))) {
      _myAway++;
      _steadySince = _serverNow;
      setAwayCount(widget.sessionId, _uid, _myAway)
          .catchError((Object e) => debugPrint('away count not saved: $e'));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Your lamp flickered while you were away. '
                'Welcome back.')));
      }
    }
    _lastWritten = null; // rewrite my real state (studying or break)
    _check();
  }

  @override
  void dispose() {
    _life.dispose();
    keepScreenOn(false);
    clearLit(_uid).catchError((Object e) => debugPrint('lit not cleared: $e'));
    _calmTimer?.cancel();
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

    // Finished wins over "partner left": both phones finish at the same moment.
    if (phase == Phase.finished) {
      _done = true;
      if (_lastWritten != null) AppHaptics.phaseChange(); // watched it finish
      // set() on fixed paths: safe even if both phones or a reload repeat it.
      saveHistory(_uid, widget.sessionId, s, completed: true)
          .catchError((Object e) => debugPrint('history not saved: $e'));
      if (s.status == 'active') {
        markCompleted(widget.sessionId)
            .catchError((Object e) => debugPrint('status not saved: $e'));
      }
      Navigator.pushReplacement(
          context, inkRoute(SummaryScreen(
              sessionId: widget.sessionId, session: s, completed: true)));
      return;
    }

    final partnerState = s.states[s.partnerOf(_uid)];
    // "completed" is a normal finish, never "partner left".
    if (shouldSaveEndedEarly(s.status, partnerState)) {
      _done = true;
      // Same fixed-path set(): written once even if the screen rebuilds.
      saveHistory(_uid, widget.sessionId, s, completed: false)
          .catchError((Object e) => debugPrint('history not saved: $e'));
      // Let the partner's lamp fade out (600 ms) before the same dialog as
      // before; with reduced motion there is no fade, so no wait.
      setState(() => _partnerLeft = true);
      Future.delayed(
          animationsOn(context)
              ? const Duration(milliseconds: 600)
              : Duration.zero, () {
        if (mounted) _showPartnerLeft();
      });
      return;
    }

    // Shared flame: a partner who starts or stops flickering resets the
    // "steady" counter (UI only, nothing is written).
    final flick = isFlickering(partnerState, s.awaySince[s.partnerOf(_uid)],
        _serverNow.millisecondsSinceEpoch);
    if (flick != _partnerWasFlickering) _steadySince = _serverNow;
    _partnerWasFlickering = flick;

    // While I am away my state stays "away" (written in _left).
    if (_awayAt != null) return;

    // Write my state only when the phase changed.
    final wanted = phase == Phase.focus ? 'studying' : 'break';
    // Buzz on a real phase change only, not on the first tick after opening.
    // Uses the phone's touch-feedback setting; no permission needed.
    if (_lastWritten != null && wanted != _lastWritten) AppHaptics.phaseChange();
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
    // Chip: radius 12, 48 dp tall touch target (greyed when disabled).
    final chip = OutlinedButton.styleFrom(
      minimumSize: const Size(0, 48),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: AppText.bodySmall,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Quiet on purpose: an optional extra, the lamps are the screen.
              Text('Quick messages',
                  style: AppText.bodySmall.copyWith(color: mutedOf(context))),
              Text(hint, style: AppText.caption.copyWith(color: mutedOf(context))),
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
      icon: AppIcons.partnerLeft,
      background: AppColors.seaglassSoft, // the partner's hue
      title: "${_partnerName(s)}'s lamp went out. Yours is still lit.",
      body: 'They ended the session or lost their connection. You can finish '
          'here or study beside someone new.',
      actions: (ctx) => [
        FilledButton(
            onPressed: () {
              _closeSession();
              findNewPartner(context, s);
            },
            child: const Text('Light your lamp again')),
        OutlinedButton(
            onPressed: () {
              _closeSession();
              goHome(context);
            },
            child: const Text('Back to home')),
      ],
    );
  }

  /// I am leaving after my partner's lamp went out: close the session for
  /// good. Without this my state stayed "studying", so a partner whose phone
  /// had only lost its connection came back to a session that looked alive.
  void _closeSession() => endSession(widget.sessionId, _uid)
      .catchError((Object e) => debugPrint('session not closed: $e'));

  /// Partner is shown only by nickname, never email or uid.
  String _partnerName(SessionModel? s) =>
      s?.names[s.partnerOf(_uid)] ?? 'Anonymous student';

  /// Figma frame 18: "Keep studying" is the main button on purpose.
  Future<void> _confirmEnd() async {
    final ok = await showFigmaDialog<bool>(
      context,
      icon: AppIcons.endSession,
      title: 'End session early?',
      body: 'Your partner will see that you left, and this session will count '
          'as ended early.',
      actions: (ctx) => [
        FilledButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep studying')),
        // Low emphasis: only one filled button per screen.
        TextButton(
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
          reported
              ? inkRoute(const ReportSentScreen())
              : MaterialPageRoute(builder: (_) => const MainTabs()),
          (_) => false);
    } else {
      Navigator.pushReplacement(
          context, inkRoute(SummaryScreen(
              sessionId: widget.sessionId, session: s, completed: false)));
    }
  }

  // Display text for each stored reason (stored values stay unchanged).
  static const _reasonLabels = {
    'Inappropriate behaviour': 'Inappropriate behaviour',
    'Not studying': 'Not studying / disruptive',
    'Spam': 'Spam or advertising',
    'Other': 'Something else',
  };

  /// "Report a problem" sheet. Returns the chosen reason.
  Future<String?> _pickReason() {
    String? picked;
    return showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheet) => StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Report a problem', style: AppText.h2),
              const SizedBox(height: 6),
              Text(
                  'Reports are anonymous. The session ends for you right away.',
                  style: AppText.bodySmall.copyWith(color: mutedOf(context))),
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
                        // On ink: alert is a fill/icon colour; the label stays star.
                        decoration: picked == r
                            ? BoxDecoration(
                                color: AppColors.alertSoft,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                    color: AppColors.alert, width: 1.5))
                            : cardDecoration(context),
                        child: Row(children: [
                          PhosphorIcon(
                              picked == r
                                  ? AppIcons.radioOn
                                  : AppIcons.radioOff,
                              color: picked == r
                                  ? AppColors.alert
                                  : mutedOf(context)),
                          const SizedBox(width: 12),
                          Text(_reasonLabels[r] ?? r, style: AppText.body),
                        ]),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              FilledButton(
                style: dangerStyle,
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

  /// Partner state as the lamp should show it. Once "partner left" was
  /// decided in _check (which can also come from status "ended"), the lamp
  /// goes out even if the partner's own state was never written.
  String? _partnerLampState(SessionModel? s) {
    if (_partnerLeft) return 'ended';
    final p = s?.partnerOf(_uid);
    // "away" shows only after the 10 s grace (shared flame).
    return shownState(s?.states[p], s?.awaySince[p],
        _serverNow.millisecondsSinceEpoch);
  }

  /// The two lamps on the table with the pool of light between them, the
  /// partner's status chip, and the partner's streak. Never shows an email
  /// or uid: only the nickname or "Anonymous student".
  Widget _lampRow(SessionModel? s,
      {required String? myState,
      required bool focus,
      required double poolFraction,
      required int? ignition,
      required List<DotState> dots}) {
    final partner = s?.partnerOf(_uid);
    final partnerState = _partnerLampState(s);
    final streak = s?.streaks[partner];
    // The desk is about a third of the screen: big enough to be the screen's
    // centre, small enough that the timer and controls stay in view.
    final deskH = (MediaQuery.sizeOf(context).height * 0.3).clamp(170.0, 260.0);
    return Column(children: [
      // One breathing controller for the cycle dots (right under the timer),
      // both lamps and the room.
      Breathing(
        builder: (context, breath) => Column(children: [
          CycleDots(dots, breath: breath),
          // Shared flame: how long both lamps have burned without a flicker
          // (focus only, once the lamps are lit). A reason not to leave.
          if (focus && ignition == null && s?.startedAt != null) ...[
            const SizedBox(height: 8),
            Text(
              'Steady flame · ${steadyMinutes(_steadySince ?? s!.startedAt!.add(const Duration(seconds: 3)), _serverNow)} min',
              style: AppText.caption.copyWith(color: mutedOf(context)),
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            height: deskH,
            child: DeskScene(
            hero: true,
              myState: myState ?? 'off',
              myStreak: s?.streaks[_uid] ?? 0,
              partnerStreak: streak ?? 0,
              partnerState: ignition != null && partnerState != 'ended'
                  ? 'off' // dark until both ignite on the same frame
                  : partnerState,
              partnerName: _partnerName(s),
              breath: breath,
              poolFraction: poolFraction,
              radius: 28,
              // Same window, same weather (DESIGN.md 24).
              sky: skyFor(widget.sessionId),
              serverOffset: _offset,
              overlay: ignition == null
                  ? null
                  : Semantics(
                      liveRegion: true,
                      label: 'Lighting the lamps, $ignition',
                      excludeSemantics: true,
                      child: Text('$ignition',
                          style: AppText.title.copyWith(color: AppColors.lamp)),
                    ),
            ),
          ),
        ]),
      ),
      const SizedBox(height: 10),
      DeskLabels(
        // My chip follows my phase, also during the 3-2-1 ('off').
        mine: DeskLabel('You',
            myState == null ? null : (focus ? 'studying' : 'break'),
            intent: intentLabels[s?.intents[_uid] ?? widget.intent]),
        partner: DeskLabel(_partnerName(s), partnerState,
            intent: intentLabels[s?.intents[partner]]),
      ),
      PartnerStreak(streak),
      // Tells both partners they are looking out of the same window.
      Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
          'Outside your shared window: ${skyName[skyFor(widget.sessionId)]}',
          textAlign: TextAlign.center,
          style: AppText.caption.copyWith(color: mutedOf(context)),
        ),
      ),
    ]);
  }

  /// During the 3-2-1, rebuild exactly at the next whole second of elapsed
  /// time, so both lamps light on the frame ignitionPhase turns null (the
  /// 1 s ticker could be up to a second late). UI only, never writes.
  void _scheduleIgnitionTick(Duration elapsed) {
    _ignitionTick?.cancel();
    final ms = elapsed.inMilliseconds;
    final wait = ms < 0 ? -ms : 1000 - ms % 1000;
    _ignitionTick = Timer(Duration(milliseconds: wait), () {
      if (!mounted) return;
      setState(() {});
      // Both lamps just lit: one haptic for that moment, once.
      final e = _elapsed;
      if (!_ignitedBuzz && e != null && ignitionPhase(e) == null) {
        _ignitedBuzz = true;
        AppHaptics.phaseChange();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = _session, elapsed = _elapsed;
    var focus = true;
    var cycleText = '';
    var clock = '--:--';
    var progress = 0.0; // part of the current phase already done (line)
    var left = Duration.zero;
    int? ignition; // 3, 2, 1 during the first 3 s, else null
    DateTime? breakStart; // set only during a break
    if (s != null && elapsed != null) {
      final inBreak = timeIntoBreak(elapsed, s.focusMin, s.breakMin, s.cycles);
      if (inBreak != null) breakStart = DateTime.now().subtract(inBreak);
      // Read-only use of the existing timer functions.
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
    // My lamp follows my own phase (known locally, no need to wait for the
    // database); before the data or during the 3-2-1 it is unlit.
    final String? myState = s == null || elapsed == null
        ? null
        : (ignition != null ? 'off' : (focus ? 'studying' : 'break'));
    // Focus = your lamp's amber; break = the cooler muted tone (DESIGN.md 1).
    final phaseColor = focus ? AppColors.lamp : AppColors.mutedOnDark;

    // Calm session (DESIGN.md 19): during focus the extras fade away 5 s
    // after the last touch, leaving the room and the time; a touch anywhere
    // brings them back. Never hidden on a break, in the 3-2-1, or for a
    // screen-reader user.
    final shown = controlsShown(
      focus: focus,
      igniting: ignition != null,
      recentlyTouched: _touched,
      screenReader: MediaQuery.accessibleNavigationOf(context),
    );
    Widget calm(Widget child) => IgnorePointer(
          ignoring: !shown,
          child: AnimatedOpacity(
            opacity: shown ? 1 : 0,
            duration: animationsOn(context)
                ? const Duration(milliseconds: 400)
                : Duration.zero,
            curve: Curves.easeOut,
            child: child,
          ),
        );

    return PopScope(
      canPop: false, // leaving must go through "End session"
      child: Scaffold(
        body: Listener(
          // Any touch (even on the hidden buttons) wakes the controls first.
          behavior: HitTestBehavior.translucent,
          onPointerDown: (_) => _wake(),
          child: SafeArea(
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
                        style: AppText.caption.copyWith(color: mutedOf(context))),
                  ]),
                  const SizedBox(height: 24),
                  Text(focus ? 'Focus time' : 'Break time',
                      textAlign: TextAlign.center,
                      style: AppText.h2.copyWith(color: mutedOf(context))),
                  FittedBox(
                    fit: BoxFit.scaleDown, // 72 pt still fits a 320 px phone
                    child: Text(clock, style: AppText.timer),
                  ),
                  const SizedBox(height: 8),
                  _lampRow(s,
                      myState: myState,
                      focus: focus,
                      poolFraction: 1 - progress, // = remaining / phase length
                      ignition: ignition,
                      dots: s == null || elapsed == null
                          ? const []
                          : cycleDots(
                              elapsed, s.focusMin, s.breakMin, s.cycles)),
                  const SizedBox(height: 16),
                  // The value changes once a second; animating each step
                  // over that second makes the line glide, not jump.
                  // Reduce motion: it simply jumps once a second.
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
                      // e.g. "18 minutes 42 seconds remaining, partner studying"
                      semanticsLabel:
                          progressLabel(left, _partnerLampState(s)),
                      semanticsValue: '${(value * 100).round()} percent',
                    ),
                  ),
                  // Breathe together (DESIGN.md 23): during a break, both
                  // phones guide the same breath, from the shared clock.
                  if (breakStart != null) ...[
                    const SizedBox(height: 24),
                    BreatheTogether(breakStart: breakStart),
                  ],
                  const SizedBox(height: 24),
                  calm(_quickSection(s)),
                ],
              ),
            ),
            calm(Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              // Both low emphasis (DESIGN.md 6): the timer is the screen.
              child: Row(children: [
                Expanded(
                  child: TextButton(
                      onPressed: _confirmEnd, child: const Text('End session')),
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
            )),
          ]),
        ),
        ),
      ),
    );
  }

  /// Shows the controls and hides them again after 5 s without a touch.
  void _wake() {
    _calmTimer?.cancel();
    if (!_touched) setState(() => _touched = true);
    _calmTimer = Timer(calmAfter, () {
      if (mounted) setState(() => _touched = false);
    });
  }
}
