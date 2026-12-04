import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import '../theme/app_icons.dart';
import '../models/history_entry.dart';
import '../services/badge_logic.dart';
import '../services/history_logic.dart';
import '../services/streak_logic.dart';
import '../services/history_service.dart';
import '../theme/app_theme.dart';
import '../widgets/insights_card.dart';
import '../widgets/ui.dart';
import 'create_account_screen.dart';

/// Journey (DESIGN.md 11.6): a statistics page. Big numbers for the chosen
/// Day / Week / Month, a bar chart, then the sessions grouped by day.
/// Everything is computed on the phone from the history it already reads.
class HistoryScreen extends StatefulWidget {
  final VoidCallback onFindPartner; // switches to the Home tab
  const HistoryScreen({super.key, required this.onFindPartner});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late final Stream<List<HistoryEntry>> _history =
      watchHistory(FirebaseAuth.instance.currentUser!.uid);
  StatsRange _range = StatsRange.week;

  /// Big Fraunces number with a small unit after it ("12 sessions").
  Widget _bigNumber(String value, String unit) => Text.rich(
        TextSpan(children: [
          TextSpan(
              text: value,
              style: AppText.title.copyWith(fontWeight: FontWeight.w300)),
          TextSpan(
              text: ' $unit',
              style: AppText.body.copyWith(color: mutedOf(context))),
        ]),
      );

  Widget _chart(List<HistoryEntry> history, DateTime now) {
    final minutes = minutesPerDay(history, _range, now);
    if (_range == StatsRange.week) {
      final monday = rangeStart(StatsRange.week, now);
      return WeekChart(minutes,
          today: DateTime(monday.year, monday.month, monday.day + 6),
          highlight: now.weekday - 1);
    }
    // Month: one thin bar per day, a day number every week.
    return BarChart(
      minutes,
      labels: [
        for (var i = 0; i < minutes.length; i++) i % 7 == 0 ? '${i + 1}' : '',
      ],
      highlight: now.day - 1,
      showValues: false,
    );
  }

  Widget _list(List<HistoryEntry> all) {
    final now = DateTime.now();
    final entries = entriesIn(all, _range, now);
    final focused = focusedMinutes(entries);
    final groups = <String, List<HistoryEntry>>{};
    for (final h in entries) {
      groups.putIfAbsent(dayLabel(h.startedAt, now), () => []).add(h);
    }
    return ListView(
      padding: EdgeInsets.fromLTRB(24, 8, 24, tabBottomInset(context)),
      children: [
        const Text('Journey', style: AppText.h1),
        const SizedBox(height: 16),
        // Guest with something worth keeping (1+ completed session) only;
        // the whole banner opens Create account. Profile always shows its own.
        if ((FirebaseAuth.instance.currentUser?.isAnonymous ?? true) &&
            all.any((h) => h.completed)) ...[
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
          const SizedBox(height: 16),
        ],
        _ProgressCard(all, now),
        const SizedBox(height: 16),
        InsightsCard(all, now),
        const SizedBox(height: 16),
        SegmentedButton<StatsRange>(
          showSelectedIcon: false,
          style: SegmentedButton.styleFrom(
            // On the night page: selected = lit (lamp fill, ink text 8.5:1).
            selectedBackgroundColor: AppColors.lamp,
            selectedForegroundColor: AppColors.ink,
            foregroundColor: AppColors.star,
            side: const BorderSide(color: AppColors.mutedOnDark),
            minimumSize: const Size(0, 48),
          ),
          segments: const [
            ButtonSegment(
                value: StatsRange.day, label: Text('D'), tooltip: 'Day'),
            ButtonSegment(
                value: StatsRange.week, label: Text('W'), tooltip: 'Week'),
            ButtonSegment(
                value: StatsRange.month, label: Text('M'), tooltip: 'Month'),
          ],
          selected: {_range},
          onSelectionChanged: (s) => setState(() => _range = s.first),
        ),
        const SizedBox(height: 24),
        Wrap(spacing: 24, runSpacing: 8, children: [
          _bigNumber('${entries.length}',
              entries.length == 1 ? 'session' : 'sessions'),
          _bigNumber(formatMinutes(focused), 'focused'),
          if (entries.isNotEmpty)
            _bigNumber('${finishedPercent(entries)}%', 'finished'),
        ]),
        if (_range != StatsRange.day) ...[
          const SizedBox(height: 24),
          _chart(all, now),
        ],
        const SizedBox(height: 32),
        if (entries.isEmpty)
          const HairlineNote('No sessions yet')
        else
          for (final g in groups.entries) ...[
            GroupedList(title: g.key, children: [
              for (final h in g.value) HistoryRow(h, day: g.key),
            ]),
            const SizedBox(height: 20),
          ],
      ],
    );
  }

  /// Nothing in the history at all: the same "Journey" title as the filled
  /// page, then a centred note and the way to start.
  Widget _empty() => Padding(
        padding: EdgeInsets.fromLTRB(24, 8, 24, tabBottomInset(context)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('Journey', style: AppText.h1),
          const Spacer(),
          const HairlineNote('No sessions yet'),
          const SizedBox(height: 12),
          Text(
              'Finish a study session and your journey starts here.',
              textAlign: TextAlign.center,
              style: AppText.body.copyWith(color: mutedOf(context))),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
                onPressed: widget.onFindPartner,
                child: const Text('Light your lamp')),
          ),
          const Spacer(),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    // Night page (DESIGN.md 14): the same ink as the room on Home.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: inkSystemBars,
      child: Theme(
        data: inkTheme(),
        child: Scaffold(
          body: SafeArea(
            bottom: false, // tabBottomInset keeps the end above the nav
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
        ),
      ),
    );
  }
}

/// Top of Journey: my live streak and the next badge with a progress bar.
/// Mine only: nothing here is shared or ranked (IR 1.5.4). Everything is
/// computed from the history already loaded.
class _ProgressCard extends StatelessWidget {
  final List<HistoryEntry> history;
  final DateTime now;
  const _ProgressCard(this.history, this.now);

  @override
  Widget build(BuildContext context) {
    final streak = liveStreakFromHistory(history, now);
    final next = nextMilestone(history);
    final muted = mutedOf(context);
    final days = '${streak.days} day${streak.days == 1 ? '' : 's'}';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(context),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          PhosphorIcon(AppIcons.lamp,
              size: 22,
              color: AppColors.star,
              duotoneSecondaryColor: AppColors.lamp,
              duotoneSecondaryOpacity: 1),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
                streak.days == 0 ? 'No streak yet' : 'Streak: $days',
                style: AppText.bodyLarge),
          ),
          if (streak.restsLeft > 0)
            Text(
                '${streak.restsLeft} rest night${streak.restsLeft == 1 ? '' : 's'}',
                style: AppText.caption.copyWith(color: muted)),
        ]),
        if (next != null) ...[
          const SizedBox(height: 16),
          Semantics(
            label: 'Next badge ${next.badge.title}, '
                '${(next.fraction * 100).round()} percent',
            excludeSemantics: true,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Next: ${next.badge.title}',
                  style: AppText.bodySmall.copyWith(color: muted)),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: next.fraction,
                  minHeight: 8,
                  color: AppColors.lamp,
                  backgroundColor: AppColors.lampSoft,
                ),
              ),
              const SizedBox(height: 6),
              Text(next.badge.hint,
                  style: AppText.caption.copyWith(color: muted)),
            ]),
          ),
        ],
      ]),
    );
  }
}

/// Centred quiet text with a hairline on both sides (DESIGN.md 11.6).
class HairlineNote extends StatelessWidget {
  final String text;
  const HairlineNote(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Row(children: [
        const Expanded(child: Divider(thickness: 0.5)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(text,
              style: AppText.bodySmall.copyWith(color: mutedOf(context))),
        ),
        const Expanded(child: Divider(thickness: 0.5)),
      ]);
}

/// Bars drawn with plain Containers (no chart package). Each bar's height is
/// its minutes relative to the busiest bar; [highlight] (today) is ink.
class BarChart extends StatelessWidget {
  final List<int> minutes;
  final List<String> labels; // one per bar, may be ''
  final int? highlight;
  final bool showValues;
  final double maxBar;
  const BarChart(
    this.minutes, {
    super.key,
    required this.labels,
    this.highlight,
    this.showValues = true,
    this.maxBar = 80,
  });

  @override
  Widget build(BuildContext context) {
    final top = minutes.fold(0, (a, b) => a > b ? a : b);
    // Today: ink on paper, lamp on ink (Journey); other days muted (3:1+).
    final today = isInk(context) ? AppColors.lamp : AppColors.ink;
    final other = mutedOf(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < minutes.length; i++)
          Expanded(
            child: Semantics(
              label: '${minutes[i]} minutes',
              child: Column(children: [
                if (showValues) ...[
                  Text(minutes[i] == 0 ? '' : '${minutes[i]}',
                      style: AppText.caption.copyWith(color: mutedOf(context))),
                  const SizedBox(height: 4),
                ],
                // Width as a fraction, so 7 or 31 bars both fit a 320 px phone.
                FractionallySizedBox(
                  widthFactor: 0.6,
                  child: Container(
                    // A 4px stub keeps empty days visible as a baseline.
                    height: top == 0 ? 4 : 4 + (maxBar - 4) * minutes[i] / top,
                    decoration: BoxDecoration(
                      color: i == highlight ? today : other,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(labels[i],
                    maxLines: 1,
                    overflow: TextOverflow.visible,
                    softWrap: false,
                    style: AppText.caption.copyWith(
                        color: i == highlight ? today : other)),
              ]),
            ),
          ),
      ],
    );
  }
}

/// Seven bars with weekday initials (M T W T F S S). [today] is the date of
/// the LAST bar; [highlight] marks the bar for the actual day.
class WeekChart extends StatelessWidget {
  final List<int> minutes; // 7 values, oldest first
  final DateTime today;
  final int highlight;
  final bool showValues;
  final double maxBar;
  const WeekChart(
    this.minutes, {
    super.key,
    required this.today,
    this.highlight = 6,
    this.showValues = true,
    this.maxBar = 80,
  });

  static const _letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) => BarChart(
        minutes,
        // weekday of the bar's date: today minus (6 - i) days
        labels: [
          for (var i = 0; i < 7; i++)
            _letters[DateTime(today.year, today.month, today.day - (6 - i))
                    .weekday -
                1],
        ],
        highlight: highlight,
        showValues: showValues,
        maxBar: maxBar,
      );
}

/// One session in a grouped list: result icon, "25 / 5 session",
/// "Today · 10:42", and Completed / Ended early.
class HistoryRow extends StatelessWidget {
  final HistoryEntry entry;
  final String day;
  final VoidCallback? onTap;
  const HistoryRow(this.entry, {super.key, required this.day, this.onTap});

  String _two(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final h = entry;
    final custom = h.presetId.startsWith('c');
    // success is a dark-only colour; on paper the darker successText.
    final good = isInk(context) ? AppColors.success : AppColors.successText;
    final muted = mutedOf(context);
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(children: [
            PhosphorIcon(
              h.completed ? AppIcons.done : AppIcons.cancel,
              size: 22,
              color: h.completed ? good : muted,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        '${custom ? 'Custom ' : ''}${h.focusMin} / ${h.breakMin} session',
                        style: AppText.bodyLarge),
                    Text(
                        '$day · ${_two(h.startedAt.hour)}:${_two(h.startedAt.minute)}',
                        style: AppText.bodySmall.copyWith(color: muted)),
                  ]),
            ),
            Text(h.completed ? 'Completed' : 'Ended early',
                style: AppText.caption
                    .copyWith(color: h.completed ? good : muted)),
          ]),
        ),
      ),
    );
  }
}
