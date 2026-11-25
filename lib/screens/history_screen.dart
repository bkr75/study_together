import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/history_entry.dart';
import '../services/history_logic.dart';
import '../services/history_service.dart';
import '../services/streak_logic.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'create_account_screen.dart';

/// Figma frames 24 "History", 25 "History – empty", 44 "History – guest".
class HistoryScreen extends StatefulWidget {
  final VoidCallback onFindPartner; // switches to the Home tab
  const HistoryScreen({super.key, required this.onFindPartner});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late final Stream<List<HistoryEntry>> _history =
      watchHistory(FirebaseAuth.instance.currentUser!.uid);

  Widget _empty() => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const IconTile.circle(Icons.schedule, size: 120),
          const SizedBox(height: 24),
          const Text('No sessions yet', style: AppText.h1),
          const SizedBox(height: 12),
          Text(
              'Finish a study session and it will show up here with your streak.',
              textAlign: TextAlign.center,
              style: AppText.body.copyWith(color: AppColors.muted)),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
                onPressed: widget.onFindPartner,
                child: const Text('Find a partner')),
          ),
        ]),
      );

  Widget _list(List<HistoryEntry> history) {
    final now = DateTime.now();
    final streak = streakFromHistory(history, now);
    final rows = <Widget>[];
    String? lastDay;
    for (final h in history) {
      final day = dayLabel(h.startedAt, now);
      if (day != lastDay) {
        rows.add(Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 8),
          child: Text(day, style: AppText.h3.copyWith(color: AppColors.muted)),
        ));
        lastDay = day;
      }
      rows.add(Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: HistoryRow(h, day: day),
      ));
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      children: [
        const Text('History', style: AppText.h1),
        const SizedBox(height: 14),
        if (FirebaseAuth.instance.currentUser?.isAnonymous ?? true) ...[
          // Guest only: the whole banner opens Create account.
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const CreateAccountScreen())),
            child: const SaveBanner(
              title: 'History stays on this device',
              body: 'Create an account so your history and streak follow you '
                  'to any device.',
            ),
          ),
          const SizedBox(height: 14),
        ],
        Row(children: [
          Expanded(
            child: StatTile(
                icon: Icons.local_fire_department_outlined,
                iconColor: AppColors.honey,
                iconBackground: AppColors.honeySoft,
                value: '$streak day${streak == 1 ? '' : 's'}',
                label: 'Streak'),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: StatTile(
                icon: Icons.group_outlined,
                iconColor: AppColors.primaryDark,
                iconBackground: AppColors.primarySoft,
                value: '${history.length}',
                label: 'Sessions'),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: StatTile(
                icon: Icons.schedule,
                iconColor: AppColors.sage,
                iconBackground: AppColors.sageSoft,
                value: formatMinutes(focusedMinutes(history)),
                label: 'Focused'),
          ),
        ]),
        ...rows,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: StreamBuilder<List<HistoryEntry>>(
          stream: _history,
          builder: (context, snap) {
            if (!snap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            return snap.data!.isEmpty ? _empty() : _list(snap.data!);
          },
        ),
      ),
    );
  }
}

/// History Row component: result tile, "25 / 5 session", "Today · 10:42",
/// and Completed / Ended early.
class HistoryRow extends StatelessWidget {
  final HistoryEntry entry;
  final String day;
  const HistoryRow(this.entry, {super.key, required this.day});

  String _two(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final h = entry;
    final custom = h.presetId.startsWith('c');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: cardDecoration(),
      child: Row(children: [
        h.completed
            ? const IconTile(Icons.check,
                background: AppColors.sageSoft, color: AppColors.sage)
            : const IconTile(Icons.close),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
                '${custom ? 'Custom ' : ''}${h.focusMin} / ${h.breakMin} session',
                style: AppText.bodyLarge),
            Text('$day · ${_two(h.startedAt.hour)}:${_two(h.startedAt.minute)}',
                style: AppText.bodySmall.copyWith(color: AppColors.muted)),
          ]),
        ),
        Text(h.completed ? 'Completed' : 'Ended early',
            style: AppText.caption.copyWith(
                color: h.completed ? AppColors.sage : AppColors.muted)),
      ]),
    );
  }
}
