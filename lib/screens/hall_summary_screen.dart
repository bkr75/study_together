import 'package:flutter/material.dart';
import '../models/preset.dart';
import '../models/session_model.dart';
import '../services/hall_logic.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import '../widgets/lamp.dart';
import '../widgets/ui.dart';
import 'hall_wait_screen.dart';
import 'home_screen.dart';
import 'main_tabs.dart';

/// Back to the tabs, then straight into the hall queue with the same settings.
void findNewHall(BuildContext context, SessionModel s) {
  final nav = Navigator.of(context);
  nav.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MainTabs()), (_) => false);
  nav.push(inkRoute(
      HallWaitScreen(preset: Preset.custom(s.focusMin, s.breakMin, s.cycles))));
}

/// Summary of a study hall (ink). The history entry was saved by the hall
/// screen; there is no check-in or thank-you here (a hall is one quiet room).
class HallSummaryScreen extends StatelessWidget {
  final SessionModel session; // as it was when the screen closed
  final String myUid;
  final bool completed;
  const HallSummaryScreen(
      {super.key,
      required this.session,
      required this.myUid,
      required this.completed});

  @override
  Widget build(BuildContext context) {
    final s = session;
    final minutes = s.focusMin * s.cycles;
    final others = s.members.length - 1;
    return Scaffold(
      body: SafeArea(
        child: FillScroll(children: [
          const SizedBox(height: 24),
          // The hall as it ended: after a full session every lamp is lit;
          // after leaving early only mine is.
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final m in [myUid, ...s.members.where((x) => x != myUid)])
                // Expanded: three equal slots, so a long nickname or a large
                // text size wraps inside its slot instead of overflowing.
                Expanded(
                  child: LampWidget(
                    state: completed || m == myUid ? 'studying' : 'break',
                    isMine: m == myUid,
                    label:
                        m == myUid ? 'You' : hallLabel(s.members, s.names, m),
                    size: 72,
                    twoLineLabel: true,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 28),
          Text(
              completed
                  ? 'You and $others other${others == 1 ? '' : 's'} kept '
                      'your lamps lit for $minutes min.'
                  : 'You left the hall early',
              textAlign: TextAlign.center,
              style: AppText.h1),
          const SizedBox(height: 12),
          Text(
              completed
                  ? 'Nice work. Rest your eyes for a minute.'
                  : "That's okay. Every minute of focus counts, and you can "
                      'sit down again whenever you are ready.',
              textAlign: TextAlign.center,
              style: AppText.body.copyWith(color: mutedOf(context))),
          if (completed) ...[
            const SizedBox(height: 24),
            Row(children: [
              Expanded(
                child: StatTile(
                    icon: AppIcons.focusTime,
                    iconColor: AppColors.lamp,
                    value: '$minutes min',
                    label: 'Focused'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatTile(
                    icon: AppIcons.cycles,
                    iconColor: AppColors.seaglass,
                    value: '${s.cycles} / ${s.cycles}',
                    label: 'Cycles'),
              ),
            ]),
          ],
          const Spacer(),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => findNewHall(context, s),
            child: const Text('Join another hall'),
          ),
          const SizedBox(height: 8),
          TextButton(
              onPressed: () => goHome(context),
              child: const Text('Back to home')),
        ]),
      ),
    );
  }
}
