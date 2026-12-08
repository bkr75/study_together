import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/preset.dart';
import '../models/session_extras.dart';
import '../services/pairing_logic.dart';
import '../services/motion_settings.dart';
import '../services/pairing_service.dart';
import '../theme/app_haptics.dart';
import '../theme/app_theme.dart';
import '../widgets/desk_scene.dart';
import '../widgets/lamp.dart';
import '../widgets/ui.dart';
import 'session_screen.dart';

/// Waiting (ink): your lamp is lit while we look for a partner.
class WaitingScreen extends StatefulWidget {
  final Preset preset;
  final String? intent; // optional "working on" id, passed on to the session
  final int streak; // my live streak, for the things in my room
  const WaitingScreen(
      {super.key, required this.preset, this.intent, this.streak = 0});

  @override
  State<WaitingScreen> createState() => _WaitingScreenState();
}

class _WaitingScreenState extends State<WaitingScreen> {
  final _uid = FirebaseAuth.instance.currentUser!.uid;
  StreamSubscription<String?>? _sub;
  StreamSubscription<bool>? _connSub;
  bool _wasOffline = false;
  int _ticks = 0;
  String? _error;
  bool _opened = false; // guard against navigating twice
  // UI only: how long I have been waiting (never written to Firebase).
  final _since = DateTime.now();
  Timer? _ticker;
  bool _keepWaiting = false; // "Keep waiting" hides the still-looking hint
  bool _found = false; // UI only: a partner was matched, session opening
  // Smart matching (Phase 11.2): first the queue of students doing the same
  // kind of work, then (after 30 s) the queue for everyone on this length.
  late String _queueId = queueIdFor(widget.preset.id, widget.intent);
  bool _widening = false;

  @override
  void initState() {
    super.initState();
    _start();
    // The server removes my waiting slot when the connection drops
    // (onDisconnect); when it is back, queue again so the screen never waits
    // for a slot that no longer exists (findPartner is safe to repeat: it
    // stops if my slot is still there, or matches whoever is waiting).
    _connSub = watchConnected().listen((on) {
      if (!on) {
        _wasOffline = true;
        return;
      }
      if (!_wasOffline || _opened || _widening || !mounted) return;
      _wasOffline = false;
      findPartner(widget.preset, _uid, queueId: _queueId)
          .catchError((Object e) => debugPrint('queue again failed: $e'));
    });
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      // Every 30 s: keep my slot from going stale while I wait (2 minutes).
      if (!_found && !_widening && ++_ticks % 30 == 0) {
        refreshWaiting(widget.preset, queueId: _queueId)
            .catchError((Object e) => debugPrint('slot not refreshed: $e'));
      }
      if (!_found &&
          !_widening &&
          shouldWiden(
              queueId: _queueId,
              presetId: widget.preset.id,
              waited: DateTime.now().difference(_since))) {
        _widen();
      }
      setState(() {});
    });
  }

  /// First clear an old match pointer, THEN listen (so a leftover pointer can
  /// never open an old session), then look for a partner. Listening still
  /// starts before findPartner, so a very fast match is never missed.
  Future<void> _start() async {
    try {
      await clearOldMatch(_uid);
    } catch (e) {
      debugPrint('old match not cleared: $e'); // searching still works
    }
    if (!mounted) return;
    _sub = watchMatch(_uid).listen(_onMatch,
        onError: (Object e) => setState(() => _error = e.toString()));
    findPartner(widget.preset, _uid, queueId: _queueId)
        .catchError((Object e) => setState(() => _error = e.toString()));
  }

  /// Nobody doing the same work came: move to the queue for everyone.
  Future<void> _widen() async {
    _widening = true;
    try {
      final held = await leaveQueue(widget.preset, _uid, _queueId);
      if (!held) {
        // My slot was taken: someone matched me just now. Give the match
        // pointer a moment; if it does not come, widen anyway.
        await Future<void>.delayed(const Duration(seconds: 3));
      }
      if (!mounted || _opened) return;
      setState(() => _queueId = widget.preset.id);
      await findPartner(widget.preset, _uid);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      _widening = false;
    }
  }

  Future<void> _onMatch(String? sessionId) async {
    if (sessionId == null || _opened) return;
    _opened = true;
    // "Someone sat down": the empty seat's lamp comes on dimly (the session
    // then lights both fully with its 3-2-1). One haptic on that moment.
    final linger = animationsOn(context);
    setState(() => _found = true);
    AppHaptics.partnerJoined();
    await clearMatch(widget.preset, _uid, queueId: _queueId);
    if (linger) await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    Navigator.pushReplacement(
        context,
        inkRoute(SessionScreen(sessionId: sessionId, intent: widget.intent)));
  }

  Future<void> _cancel() async {
    try {
      await cancelWaiting(widget.preset, _uid, queueId: _queueId);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _sub?.cancel();
    _connSub?.cancel();
    super.dispose();
  }

  /// The desk: your lamp lit (breathing), the empty seat's lamp dark until
  /// someone sits down. Takes the spare height, at least 220 px.
  Widget _desk() => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 220),
        child: Breathing(
          builder: (context, breath) => DeskScene(
            hero: true,
            myState: 'studying',
            // 'break' = dim and cool: seated, not studying yet.
            partnerState: _found ? 'break' : null,
            partnerName: _found ? 'Your partner' : 'Empty seat',
            breath: breath,
            radius: 28,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final waited = DateTime.now().difference(_since);
    final still = waited.inSeconds >= 45 && !_keepWaiting;
    final p = widget.preset;
    final clock =
        '${waited.inMinutes}:${(waited.inSeconds % 60).toString().padLeft(2, '0')}';
    // Still in the same-work queue (smart matching): say so.
    final doing = _queueId != p.id ? intentDoing[widget.intent] : null;
    final left = subjectWait.inSeconds - waited.inSeconds;
    // Back button = Cancel, so we never leave a slot behind.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) => didPop ? null : _cancel(),
      // Immersive: no app bar, no bottom nav (DESIGN.md 3).
      child: Scaffold(
        body: SafeArea(
          child: FillScroll(children: [
            Expanded(child: _desk()),
            const SizedBox(height: 24),
            Text(
                _found
                    ? 'Someone sat down beside you.'
                    : doing != null
                        ? 'Looking for someone who is also $doing...'
                        : still
                            ? 'Still looking...'
                            : 'Looking for someone to study beside you...',
                textAlign: TextAlign.center,
                style: AppText.h1),
            const SizedBox(height: 12),
            Text(
                _found
                    ? 'Lighting both lamps...'
                    : doing != null
                        ? 'If nobody is $doing, we will look for anyone on the '
                            'same session in ${left < 0 ? 0 : left} s.'
                        : still
                        ? 'Students are usually around in the evening.'
                        : "We'll pair you with the next student who picks the "
                            'same session. This is anonymous.',
                textAlign: TextAlign.center,
                style: AppText.body.copyWith(color: mutedOf(context))),
            const SizedBox(height: 14),
            Center(
              child: StatusChip('${p.focusMin} / ${p.breakMin} · Waiting $clock',
                  tone: ChipTone.lamp),
            ),
            if (_error != null) ...[
              const SizedBox(height: 14),
              ErrorBanner(_error!),
            ],
            const SizedBox(height: 24),
            if (_found)
              const SizedBox(height: 54) // keeps the layout still while opening
            else if (still) ...[
              FilledButton(
                  onPressed: () => setState(() => _keepWaiting = true),
                  child: const Text('Keep waiting')),
              const SizedBox(height: 8),
              TextButton(onPressed: _cancel, child: const Text('Change session')),
            ] else
              OutlinedButton(onPressed: _cancel, child: const Text('Cancel')),
          ]),
        ),
      ),
    );
  }
}
