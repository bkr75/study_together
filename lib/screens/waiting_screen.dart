import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/preset.dart';
import '../services/pairing_service.dart';
import '../theme/app_theme.dart';
import '../widgets/lamp.dart';
import '../widgets/ui.dart';
import 'session_screen.dart';

/// Waiting (ink): your lamp is lit while we look for a partner.
class WaitingScreen extends StatefulWidget {
  final Preset preset;
  const WaitingScreen({super.key, required this.preset});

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
    await clearMatch(widget.preset, _uid);
    if (!mounted) return;
    Navigator.pushReplacement(
        context, inkRoute(SessionScreen(sessionId: sessionId)));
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

  /// Your lamp lit (breathing), the empty seat's lamp still dark.
  Widget _lamps() => Breathing(
        builder: (context, breath) => Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 120,
              child: LampWidget(
                  state: 'studying',
                  isMine: true,
                  label: 'You',
                  size: 112,
                  breath: breath),
            ),
            const SizedBox(width: 16),
            SizedBox(
              width: 120,
              child: LampWidget(
                  state: null, // unlit until someone sits down
                  isMine: false,
                  label: 'Not here yet',
                  size: 112,
                  breath: breath),
            ),
          ],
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
            const Spacer(),
            _lamps(),
            const SizedBox(height: 24),
            Text(
                still
                    ? 'Still looking...'
                    : 'Looking for someone to study beside you...',
                textAlign: TextAlign.center,
                style: AppText.h1),
            const SizedBox(height: 12),
            Text(
                still
                    ? 'Students are usually around in the evening.'
                    : "We'll pair you with the next student who picks the same "
                        'session. This is anonymous.',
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
            const Spacer(),
            const SizedBox(height: 16),
            if (still) ...[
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
