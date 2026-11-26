import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../theme/app_icons.dart';
import '../models/history_entry.dart';
import '../models/preset.dart';
import '../models/session_model.dart';
import '../services/history_service.dart';
import '../services/save_prompt.dart';
import '../services/streak_logic.dart';
import '../theme/app_theme.dart';
import '../widgets/desk_scene.dart';
import '../widgets/lamp.dart';
import '../widgets/ui.dart';
import 'create_account_screen.dart';
import 'home_screen.dart';
import 'main_tabs.dart';
import 'waiting_screen.dart';

/// Back to the tabs, then straight into the queue with the same settings.
/// Uses the normal pairing flow (WaitingScreen), nothing new.
void findNewPartner(BuildContext context, SessionModel s) {
  final nav = Navigator.of(context);
  nav.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MainTabs()), (_) => false);
  nav.push(inkRoute(
      WaitingScreen(preset: Preset.custom(s.focusMin, s.breakMin, s.cycles))));
}

/// Summary (ink): session complete or ended early.
class SummaryScreen extends StatefulWidget {
  final SessionModel session;
  final bool completed;
  const SummaryScreen(
      {super.key, required this.session, required this.completed});

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  final _uid = FirebaseAuth.instance.currentUser!.uid;
  late final Stream<List<HistoryEntry>> _history = watchHistory(_uid);

  bool _saveBanner = false; // inline "Save your progress", see initState

  @override
  void initState() {
    super.initState();
    // Guests only, after a completed session, once per install (local flag).
    takeSaveBanner(
      guest: FirebaseAuth.instance.currentUser?.isAnonymous ?? false,
      completed: widget.completed,
    ).then((show) {
      if (show && mounted) setState(() => _saveBanner = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.session;
    final done = widget.completed;
    final minutes = s.focusMin * s.cycles;
    // Partner shown only by nickname; without one, the shorter copy.
    final partner = s.names[s.partnerOf(_uid)];
    return Scaffold(
      body: SafeArea(
        child: FillScroll(children: [
          const SizedBox(height: 8),
          // The same desk as the session: after a full session both lamps
          // are still lit; ended early, only mine is (the partner's is out).
          SizedBox(
            height: 200,
            child: Breathing(
              builder: (context, breath) => DeskScene(
                myState: 'studying',
                partnerState: done ? 'studying' : 'ended',
                partnerName: partner ?? 'Anonymous student',
                breath: breath,
                radius: 28,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
              done
                  ? (partner == null
                      ? 'You kept your lamp lit for $minutes min.'
                      : 'You and $partner kept your lamps lit for $minutes min.')
                  : 'Session ended early',
              textAlign: TextAlign.center,
              style: AppText.h1),
          const SizedBox(height: 12),
          Text(
              done
                  ? 'Nice work. Rest your eyes for a minute.'
                  : "That's okay. Every minute of focus counts, and you can "
                      "start again whenever you're ready.",
              textAlign: TextAlign.center,
              style: AppText.body.copyWith(color: mutedOf(context))),
          // Numbers only for a full session: they come straight from the
          // session settings, nothing has to be estimated.
          if (done) ...[
            const SizedBox(height: 20),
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
            const SizedBox(height: 14),
            StreamBuilder<List<HistoryEntry>>(
              stream: _history,
              builder: (context, snap) {
                if (!snap.hasData) return const SizedBox.shrink();
                final n = streakFromHistory(snap.data!, DateTime.now());
                return Center(
                    child: StreakChip('Streak: $n day${n == 1 ? '' : 's'}'));
              },
            ),
          ],
          // Same banner as Profile, inline (no sheet), below the stats.
          if (_saveBanner) ...[
            const SizedBox(height: 20),
            SaveBanner(
              title: 'Save your progress',
              body: 'Create a free account so your history and streak stay '
                  'with you.',
              onCreate: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const CreateAccountScreen())),
            ),
          ],
          const Spacer(),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => findNewPartner(context, s),
            child: Text(done ? 'Light your lamp again' : 'Light your lamp'),
          ),
          const SizedBox(height: 8),
          TextButton(
              onPressed: () => goHome(context), child: const Text('Back to home')),
        ]),
      ),
    );
  }
}

/// Report sent (ink, still part of the session flow).
class ReportSentScreen extends StatelessWidget {
  const ReportSentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FillScroll(children: [
          const SizedBox(height: 24),
          const Center(
            child: IconTile.circle(AppIcons.done,
                size: 96,
                background: AppColors.inkRaised,
                color: AppColors.success),
          ),
          const SizedBox(height: 20),
          const Text('Thanks for letting us know',
              textAlign: TextAlign.center, style: AppText.h1),
          const SizedBox(height: 12),
          Text(
              "We've recorded your report and ended the session. You won't be "
              'paired with this partner again in this session.',
              textAlign: TextAlign.center,
              style: AppText.body.copyWith(color: mutedOf(context))),
          const Spacer(),
          FilledButton(
              onPressed: () => goHome(context),
              child: const Text('Back to home')),
        ]),
      ),
    );
  }
}
