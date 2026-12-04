import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/preset.dart';
import '../services/friends_logic.dart';
import '../services/friends_service.dart';
import '../services/motion_settings.dart';
import '../services/pairing_service.dart' show watchMatch;
import '../theme/app_haptics.dart';
import '../theme/app_theme.dart';
import '../widgets/desk_scene.dart';
import '../widgets/lamp.dart';
import '../widgets/ui.dart';
import 'session_screen.dart';

/// I invited a friend (Phase 11): my lamp is lit, their seat waits. The
/// friend's phone creates the session when they accept and writes my
/// match pointer, exactly like the pairing queue, so the same SessionScreen
/// opens on both phones.
class InviteWaitScreen extends StatefulWidget {
  final String friendUid;
  final String friendName;
  final Preset preset;
  const InviteWaitScreen(
      {super.key,
      required this.friendUid,
      required this.friendName,
      required this.preset});

  @override
  State<InviteWaitScreen> createState() => _InviteWaitScreenState();
}

enum _State { sending, waiting, declined, expired, found }

class _InviteWaitScreenState extends State<InviteWaitScreen> {
  final _me = FirebaseAuth.instance.currentUser!;
  StreamSubscription<String?>? _matchSub;
  StreamSubscription<Object?>? _inviteSub;
  Timer? _ticker;
  final _since = DateTime.now();
  _State _state = _State.sending;
  bool _opened = false;
  bool _sawInvite = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _start();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  Future<void> _start() async {
    try {
      // The invite clears my old match pointer first, THEN I listen, so a
      // leftover pointer can never open an old session.
      await sendInvite(_me.uid, _me.displayName?.trim() ?? '',
          widget.friendUid, widget.preset);
      if (!mounted) return;
      _matchSub = watchMatch(_me.uid).listen(_onMatch);
      _inviteSub = watchMyInvite(_me.uid, widget.friendUid).listen(_onInvite);
      setState(() => _state = _State.waiting);
    } catch (e) {
      if (mounted) {
        setState(() => _error = 'Could not send the invite. '
            'Check your connection and that you are still friends.');
      }
    }
  }

  /// The invite disappeared: accepted (a match follows in a moment) or
  /// declined. Give the match 3 seconds before saying "declined".
  void _onInvite(Object? value) {
    if (value != null) {
      _sawInvite = true;
      return;
    }
    if (!_sawInvite || _state != _State.waiting) return;
    Future<void>.delayed(const Duration(seconds: 3), () {
      if (mounted && !_opened && _state == _State.waiting) {
        setState(() => _state = _State.declined);
      }
    });
  }

  Future<void> _onMatch(String? sessionId) async {
    if (sessionId == null || _opened) return;
    _opened = true;
    final linger = animationsOn(context);
    setState(() => _state = _State.found);
    AppHaptics.partnerJoined();
    await clearInviteMatch(_me.uid);
    if (linger) await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    Navigator.pushReplacement(
        context, inkRoute(SessionScreen(sessionId: sessionId)));
  }

  Future<void> _tick() async {
    if (!mounted) return;
    if (_state == _State.waiting &&
        DateTime.now().difference(_since) >= inviteTtl) {
      // Time is up: take the invite back. If the friend accepted in the
      // same second, the cancel loses and the match still opens.
      if (await cancelInvite(_me.uid, widget.friendUid) && mounted) {
        setState(() => _state = _State.expired);
      }
      return;
    }
    setState(() {});
  }

  Future<void> _cancel() async {
    if (_state == _State.waiting || _state == _State.sending) {
      final cancelled =
          await cancelInvite(_me.uid, widget.friendUid).catchError((_) => true);
      if (!cancelled) return; // already accepted: the session is opening
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _matchSub?.cancel();
    _inviteSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.friendName;
    final p = widget.preset;
    final left = inviteTtl - DateTime.now().difference(_since);
    final secs = left.isNegative ? 0 : left.inSeconds;
    final clock = '${secs ~/ 60}:${(secs % 60).toString().padLeft(2, '0')}';
    final done = _state == _State.declined || _state == _State.expired;
    final (title, text) = switch (_state) {
      _State.sending => ('Sending your invite...', 'One moment.'),
      _State.waiting => ('Waiting for $name...',
          'Your lamp is lit. $name has $clock to accept.'),
      _State.found => ('$name sat down beside you.', 'Lighting both lamps...'),
      _State.declined => ("$name can't study right now.",
          'Try again later, or find a partner from Home.'),
      _State.expired => ('No answer from $name.',
          'The invite ran out after 2 minutes.'),
    };
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) => didPop ? null : _cancel(),
      child: Scaffold(
        body: SafeArea(
          child: FillScroll(children: [
            Expanded(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 220),
                child: Breathing(
                  builder: (context, breath) => DeskScene(
                    hero: true,
                    myState: done ? 'break' : 'studying',
                    partnerState: _state == _State.found ? 'break' : null,
                    partnerName: name,
                    breath: breath,
                    radius: 28,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(title, textAlign: TextAlign.center, style: AppText.h1),
            const SizedBox(height: 12),
            Text(text,
                textAlign: TextAlign.center,
                style: AppText.body.copyWith(color: mutedOf(context))),
            const SizedBox(height: 14),
            Center(
              child: StatusChip(
                  '${p.focusMin} / ${p.breakMin} · ${p.cycles} cycle${p.cycles == 1 ? '' : 's'}',
                  tone: ChipTone.lamp),
            ),
            if (_error != null) ...[
              const SizedBox(height: 14),
              ErrorBanner(_error!),
            ],
            const SizedBox(height: 24),
            if (_state == _State.found)
              const SizedBox(height: 54)
            else if (done || _error != null)
              FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Back'))
            else
              OutlinedButton(
                  onPressed: _cancel, child: const Text('Cancel invite')),
          ]),
        ),
      ),
    );
  }
}
