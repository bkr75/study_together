import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/preset.dart';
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
  String? _error;
  bool _opened = false; // guard against navigating twice
  // UI only: how long I have been waiting (never written to Firebase).
  final _since = DateTime.now();
  Timer? _ticker;
  bool _keepWaiting = false; // "Keep waiting" hides the still-looking hint
  bool _found = false; // UI only: a partner was matched, session opening

  @override
  void initState() {
    super.initState();
    // Listen first, so a very fast match is never missed.
    _sub = watchMatch(_uid).listen(_onMatch,
        onError: (Object e) => setState(() => _error = e.toString()));
    findPartner(widget.preset, _uid)
        .catchError((Object e) => setState(() => _error = e.toString()));
    _ticker = Timer.periodic(
        const Duration(seconds: 1), (_) => mounted ? setState(() {}) : null);
  }

  Future<void> _onMatch(String? sessionId) async {
    if (sessionId == null || _opened) return;
    _opened = true;
    // "Someone sat down": the empty seat's lamp comes on dimly (the session
    // then lights both fully with its 3-2-1). One haptic on that moment.
    final linger = animationsOn(context);
    setState(() => _found = true);
    AppHaptics.partnerJoined();
    await clearMatch(widget.preset, _uid);
    if (linger) await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    Navigator.pushReplacement(
        context,
        inkRoute(SessionScreen(sessionId: sessionId, intent: widget.intent)));
  }

  Future<void> _cancel() async {
    try {
      await cancelWaiting(widget.preset, _uid);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _sub?.cancel();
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
                    : still
                        ? 'Still looking...'
                        : 'Looking for someone to study beside you...',
                textAlign: TextAlign.center,
                style: AppText.h1),
            const SizedBox(height: 12),
            Text(
                _found
                    ? 'Lighting both lamps...'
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
