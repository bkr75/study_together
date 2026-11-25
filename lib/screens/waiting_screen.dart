import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../models/preset.dart';
import '../services/pairing_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'session_screen.dart';

/// Figma frames 10 "Waiting for partner" and 11 "Still searching".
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
  bool _keepWaiting = false; // "Keep waiting" hides the still-searching hint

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
    Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) => SessionScreen(sessionId: sessionId)));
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

  /// Concentric circles with the person icon in the middle (Figma graphic).
  Widget _radar() => SizedBox.square(
        dimension: 230,
        child: Stack(alignment: Alignment.center, children: [
          for (final (size, alpha) in const [(230.0, 0.6), (170.0, 1.0)])
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.lampSoft.withValues(alpha: alpha)),
            ),
          Container(
            width: 108,
            height: 108,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.ink.withValues(alpha: 0.35)),
          ),
          const IconTile.circle(PhosphorIconsDuotone.user,
              size: 64, background: AppColors.ink, color: AppColors.star),
          const Positioned(top: 30, right: 36, child: _Dot(AppColors.successText)),
          const Positioned(bottom: 66, left: 30, child: _Dot(AppColors.lamp)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final waited = DateTime.now().difference(_since);
    final still = waited.inSeconds >= 60 && !_keepWaiting;
    final p = widget.preset;
    final clock =
        '${waited.inMinutes}:${(waited.inSeconds % 60).toString().padLeft(2, '0')}';
    // Back button = Cancel, so we never leave a slot behind.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) => didPop ? null : _cancel(),
      child: Scaffold(
        appBar: topBar(context, 'Finding a partner'),
        body: FillScroll(children: [
          const Spacer(),
          Center(child: _radar()),
          const SizedBox(height: 24),
          Text(still ? 'Still searching...' : 'Looking for a partner...',
              textAlign: TextAlign.center, style: AppText.h1),
          const SizedBox(height: 12),
          Text(
              still
                  ? 'Nobody with these settings is online right now. Keep '
                      'waiting, or try a more common session like 25 / 5.'
                  : "We'll pair you with the next student who picks the same "
                      'session. This is anonymous.',
              textAlign: TextAlign.center,
              style: AppText.body.copyWith(color: AppColors.mutedOnLight)),
          const SizedBox(height: 14),
          Center(
            child: StatusChip(
                '${p.focusMin} / ${p.breakMin} · Waiting $clock',
                color: AppColors.ink,
                background: AppColors.lampSoft),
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
            OutlinedButton(
                onPressed: _cancel, child: const Text('Cancel search')),
        ]),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final Color color;
  const _Dot(this.color);
  @override
  Widget build(BuildContext context) => Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle));
}
