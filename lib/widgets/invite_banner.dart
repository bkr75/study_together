import 'dart:async';
import 'package:flutter/material.dart';
import '../services/friends_logic.dart';
import '../services/friends_service.dart';
import '../screens/session_screen.dart';
import '../theme/app_haptics.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import 'ui.dart';

/// "Sara invites you to study" (Phase 11), shown at the top of every tab
/// while an invite is live. Accept creates the session on this phone and
/// opens it; the friend's phone follows through its match pointer. There is
/// no push notification: the app must be open (future work, needs Cloud
/// Functions on the paid plan).
class InviteBanner extends StatefulWidget {
  final String uid;
  const InviteBanner({super.key, required this.uid});

  @override
  State<InviteBanner> createState() => _InviteBannerState();
}

class _InviteBannerState extends State<InviteBanner> {
  late final _invites = watchInvites(widget.uid).handleError((Object _) {});
  Timer? _ticker; // re-checks expiry while an invite is shown
  bool _busy = false;
  final _dismissed = <String>{}; // fromUid@at the student closed

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _keepTicking(bool on) {
    if (on && _ticker == null) {
      _ticker = Timer.periodic(
          const Duration(seconds: 5), (_) => mounted ? setState(() {}) : null);
    } else if (!on) {
      _ticker?.cancel();
      _ticker = null;
    }
  }

  Future<void> _accept(Invite i) async {
    setState(() => _busy = true);
    try {
      final sessionId = await acceptInvite(widget.uid, i);
      if (!mounted) return;
      if (sessionId == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('This invite is no longer available.')));
      } else {
        AppHaptics.partnerJoined();
        await Navigator.push(
            context, inkRoute(SessionScreen(sessionId: sessionId)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not join. Try again.')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _decline(Invite i) async {
    setState(() => _dismissed.add('${i.fromUid}@${i.at}'));
    await declineInvite(widget.uid, i.fromUid).catchError((Object _) {});
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<List<Invite>>(
        stream: _invites,
        builder: (context, snap) {
          // shortcut: compares with this phone's clock, not the server's;
          // inviteLive allows a minute of difference, enough for phones.
          final now = DateTime.now().millisecondsSinceEpoch;
          final live = [
            for (final i in snap.data ?? const <Invite>[])
              if (inviteLive(i.at, now) && !_dismissed.contains('${i.fromUid}@${i.at}'))
                i,
          ]..sort((a, b) => a.at.compareTo(b.at));
          _keepTicking(live.isNotEmpty);
          if (live.isEmpty) return const SizedBox.shrink();
          final i = live.first;
          final p = i.preset;
          return SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Material(
                color: Colors.transparent,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 14, 12, 12),
                  decoration: BoxDecoration(
                    color: AppColors.inkRaised,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.lamp, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                          color: AppColors.night.withValues(alpha: 0.6),
                          blurRadius: 24,
                          offset: const Offset(0, 8)),
                    ],
                  ),
                  child: Semantics(
                    liveRegion: true, // screen readers announce it
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(children: [
                          PhosphorIcon(AppIcons.invite,
                              color: AppColors.star,
                              duotoneSecondaryColor: AppColors.lamp,
                              duotoneSecondaryOpacity: 1),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text('${i.name} invites you to study',
                                style: AppText.body.copyWith(
                                    color: AppColors.star,
                                    fontWeight: FontWeight.w600)),
                          ),
                        ]),
                        const SizedBox(height: 4),
                        Padding(
                          padding: const EdgeInsets.only(left: 34),
                          child: Text(
                              '${p.focusMin} min focus · ${p.breakMin} min break · '
                              '${p.cycles} cycle${p.cycles == 1 ? '' : 's'}',
                              style: AppText.caption
                                  .copyWith(color: AppColors.mutedOnDark)),
                        ),
                        const SizedBox(height: 10),
                        Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                          TextButton(
                            style: TextButton.styleFrom(
                                foregroundColor: AppColors.star),
                            onPressed: _busy ? null : () => _decline(i),
                            child: const Text('Not now'),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            style: FilledButton.styleFrom(
                                backgroundColor: AppColors.lamp,
                                foregroundColor: AppColors.ink,
                                minimumSize: const Size(0, 44)),
                            onPressed: _busy ? null : () => _accept(i),
                            child: const Text('Study together'),
                          ),
                        ]),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
}
