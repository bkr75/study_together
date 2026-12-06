import 'dart:async';
import 'dart:math';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/preset.dart';
import '../services/hall_logic.dart';
import '../services/hall_service.dart';
import '../services/motion_settings.dart';
import '../services/pairing_service.dart' show watchConnected, watchMatch;
import '../theme/app_haptics.dart';
import '../theme/app_theme.dart';
import '../widgets/lamp.dart';
import '../widgets/ui.dart';
import 'hall_screen.dart';

/// Waiting for a study hall (ink): [hallSize] seats, each lamp lights as a
/// student sits down; the last one to arrive starts the session.
class HallWaitScreen extends StatefulWidget {
  final Preset preset;
  const HallWaitScreen({super.key, required this.preset});

  @override
  State<HallWaitScreen> createState() => _HallWaitScreenState();
}

class _HallWaitScreenState extends State<HallWaitScreen> {
  final _uid = FirebaseAuth.instance.currentUser!.uid;
  StreamSubscription<String?>? _matchSub;
  StreamSubscription<Map?>? _hallSub;
  StreamSubscription<bool>? _connSub;
  bool _wasOffline = false;
  Timer? _ticker;
  int _ticks = 0;
  final _since = DateTime.now();
  int _here = 1; // students waiting, me included (UI only)
  bool _opened = false;
  bool _found = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Listen first, so a very fast match is never missed.
    _matchSub = watchMatch(_uid).listen(_onMatch,
        onError: (Object e) => setState(() => _error = e.toString()));
    _join(freshStart: true);
    // The server removes my seat when the connection drops (onDisconnect);
    // when it is back, sit down again so the screen never waits for nothing.
    _connSub = watchConnected().listen((on) {
      if (!on) {
        _wasOffline = true;
        return;
      }
      if (!_wasOffline || _opened || !mounted) return;
      _wasOffline = false;
      _join(freshStart: false);
    });
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      // Every 30 s: keep my seat from going stale while I wait.
      if (!_opened && ++_ticks % 30 == 0) {
        refreshSeat(widget.preset, _uid)
            .catchError((Object e) => debugPrint('seat not refreshed: $e'));
      }
      setState(() {});
    });
  }

  /// Sits down in the queue. The "N of 3 here" listener is switched on only
  /// AFTER the join transaction: a listener on the same node while the
  /// transaction runs made it write my seat a second time right after I had
  /// started the hall (found in the emulator test of 6 Dec 2026), and the
  /// pairing queue, which has no listener, never did.
  Future<void> _join({required bool freshStart}) async {
    await _hallSub?.cancel();
    _hallSub = null;
    try {
      await joinHall(widget.preset, _uid, freshStart: freshStart);
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString());
      }
    }
    if (!mounted || _opened) return;
    _hallSub = watchHall(widget.preset).listen((slot) {
      if (!mounted) return;
      setState(() => _here = max(
          1, hallWaitingCount(slot, DateTime.now().millisecondsSinceEpoch)));
    }, onError: (Object _) {});
  }

  Future<void> _onMatch(String? sessionId) async {
    if (sessionId == null || _opened) return;
    _opened = true;
    final linger = animationsOn(context);
    setState(() => _found = true);
    AppHaptics.partnerJoined();
    await clearHallMatch(widget.preset, _uid);
    if (linger) await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    Navigator.pushReplacement(
        context, inkRoute(HallScreen(sessionId: sessionId)));
  }

  Future<void> _cancel() async {
    try {
      await cancelHall(widget.preset, _uid);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _matchSub?.cancel();
    _hallSub?.cancel();
    _connSub?.cancel();
    super.dispose();
  }

  /// Seat 0 is me (lit); seated students are dim and cool; empty seats are out.
  Widget _seats() => Breathing(
        builder: (context, breath) => Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < hallSize; i++)
              Expanded(
                child: LampWidget(
                  state: i == 0
                      ? 'studying'
                      : (_found || i < _here ? 'break' : null),
                  isMine: i == 0,
                  label: i == 0
                      ? 'You'
                      : (_found || i < _here ? 'Seated' : 'Empty seat'),
                  size: 80,
                  twoLineLabel: true,
                  breath: breath,
                ),
              ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final waited = DateTime.now().difference(_since);
    final p = widget.preset;
    final clock =
        '${waited.inMinutes}:${(waited.inSeconds % 60).toString().padLeft(2, '0')}';
    final here = _found ? hallSize : _here;
    // Back button = Cancel, so we never leave a seat behind.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) => didPop ? null : _cancel(),
      child: Scaffold(
        body: SafeArea(
          child: FillScroll(children: [
            Expanded(child: Center(child: _seats())),
            const SizedBox(height: 24),
            Text(
                _found
                    ? 'The hall is full.'
                    : 'Waiting for ${hallSize - here} more...',
                textAlign: TextAlign.center,
                style: AppText.h1),
            const SizedBox(height: 12),
            Text(
                _found
                    ? 'Lighting every lamp...'
                    : "A study hall has $hallSize students, each with their own "
                        'lamp. It starts when the last seat is taken. This is '
                        'anonymous.',
                textAlign: TextAlign.center,
                style: AppText.body.copyWith(color: mutedOf(context))),
            const SizedBox(height: 14),
            Center(
              child: StatusChip(
                  '${p.focusMin} / ${p.breakMin} · $here of $hallSize here · $clock',
                  tone: ChipTone.lamp),
            ),
            if (_error != null) ...[
              const SizedBox(height: 14),
              ErrorBanner(_error!),
            ],
            const SizedBox(height: 24),
            if (_found)
              const SizedBox(height: 54) // keeps the layout still while opening
            else
              OutlinedButton(onPressed: _cancel, child: const Text('Cancel')),
          ]),
        ),
      ),
    );
  }
}
