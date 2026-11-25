import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../models/history_entry.dart';
import '../models/preset.dart';
import '../models/session_model.dart';
import '../services/history_service.dart';
import '../services/streak_logic.dart';
import '../theme/app_theme.dart';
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
  nav.push(MaterialPageRoute(
      builder: (_) =>
          WaitingScreen(preset: Preset.custom(s.focusMin, s.breakMin, s.cycles))));
}

/// Figma frames 22 "Session complete" and 23 "Session ended early".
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

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    if (!widget.completed || user == null || !user.isAnonymous) return;
    // Guests only, after their FIRST completed session. The new history entry
    // may not be written yet, so "at most one completed" counts as first.
    // shortcut: a guest whose 2nd session is saved late may also see it once;
    // store a "sheet shown" flag if that ever matters.
    _history.first.then((h) {
      if (mounted && h.where((e) => e.completed).length <= 1) _showSaveSheet();
    }, onError: (Object e) => debugPrint('history not read: $e'));
  }

  /// Figma frame 35 "Save your progress" sheet. "Not now" just closes it.
  void _showSaveSheet() => showModalBottomSheet(
        context: context,
        showDragHandle: true,
        backgroundColor: AppColors.paper,
        builder: (sheet) => Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(
                child: IconTile.circle(PhosphorIconsDuotone.cloudArrowUp,
                    background: AppColors.lampSoft, color: AppColors.ink),
              ),
              const SizedBox(height: 16),
              const Text('Keep your streak safe',
                  textAlign: TextAlign.center, style: AppText.h2),
              const SizedBox(height: 8),
              Text(
                  'Create a free account so your history and streak stay with '
                  'you, even if you switch phones.',
                  textAlign: TextAlign.center,
                  style: AppText.bodySmall.copyWith(color: AppColors.mutedOnLight)),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () {
                  Navigator.pop(sheet);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const CreateAccountScreen()));
                },
                child: const Text('Create account'),
              ),
              TextButton(
                  onPressed: () => Navigator.pop(sheet),
                  child: const Text('Not now')),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final s = widget.session;
    final done = widget.completed;
    return Scaffold(
      body: SafeArea(
        child: FillScroll(children: [
          const SizedBox(height: 24),
          Center(
            child: done
                ? Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                        color: AppColors.lampSoft, shape: BoxShape.circle),
                    child: const IconTile.circle(PhosphorIconsDuotone.star,
                        size: 76,
                        background: AppColors.lamp,
                        color: AppColors.star),
                  )
                : const IconTile.circle(PhosphorIconsDuotone.flag,
                    size: 96, background: AppColors.paper, color: AppColors.ink),
          ),
          const SizedBox(height: 20),
          Text(done ? 'Session complete!' : 'Session ended early',
              textAlign: TextAlign.center, style: AppText.title),
          const SizedBox(height: 12),
          Text(
              done
                  ? 'You studied together for ${s.focusMin * s.cycles} min. '
                      'Nice work.'
                  : "That's okay. Every minute of focus counts, and you can "
                      "start again whenever you're ready.",
              textAlign: TextAlign.center,
              style: AppText.body.copyWith(color: AppColors.mutedOnLight)),
          // Numbers only for a full session: they come straight from the
          // session settings, nothing has to be estimated.
          if (done) ...[
            const SizedBox(height: 20),
            Row(children: [
              Expanded(
                child: StatTile(
                    icon: PhosphorIconsDuotone.clock,
                    iconColor: AppColors.ink,
                    iconBackground: AppColors.lampSoft,
                    value: '${s.focusMin * s.cycles} min',
                    label: 'Focused'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatTile(
                    icon: PhosphorIconsDuotone.repeat,
                    iconColor: AppColors.successText,
                    iconBackground: AppColors.seaglassSoft,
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
          const Spacer(),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => findNewPartner(context, s),
            child: Text(done ? 'Find another partner' : 'Find a partner'),
          ),
          const SizedBox(height: 8),
          TextButton(
              onPressed: () => goHome(context), child: const Text('Back to home')),
        ]),
      ),
    );
  }
}

/// Figma frame 21 "Report sent".
class ReportSentScreen extends StatelessWidget {
  const ReportSentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FillScroll(children: [
          const SizedBox(height: 24),
          const Center(
            child: IconTile.circle(PhosphorIconsDuotone.check,
                size: 96, background: AppColors.seaglassSoft, color: AppColors.successText),
          ),
          const SizedBox(height: 20),
          const Text('Thanks for letting us know',
              textAlign: TextAlign.center, style: AppText.h1),
          const SizedBox(height: 12),
          Text(
              "We've recorded your report and ended the session. You won't be "
              'paired with this partner again in this session.',
              textAlign: TextAlign.center,
              style: AppText.body.copyWith(color: AppColors.mutedOnLight)),
          const Spacer(),
          FilledButton(
              onPressed: () => goHome(context),
              child: const Text('Back to home')),
        ]),
      ),
    );
  }
}
