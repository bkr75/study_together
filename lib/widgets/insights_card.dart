import 'package:flutter/material.dart';
import '../models/history_entry.dart';
import '../services/insights_logic.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import 'ui.dart';

/// Focus insights on Journey (Phase 11.3): a few plain sentences about the
/// student's OWN history (best time, lengths they finish, strongest day,
/// this week vs the last, a tip). Before 3 completed sessions it says how
/// many are still needed.
class InsightsCard extends StatelessWidget {
  final List<HistoryEntry> history;
  final DateTime now;
  const InsightsCard(this.history, this.now, {super.key});

  static const _icons = {
    InsightKind.time: AppIcons.focusTime,
    InsightKind.length: AppIcons.timer,
    InsightKind.day: AppIcons.memberSince,
    InsightKind.trend: AppIcons.performance,
    InsightKind.tip: AppIcons.tip,
  };

  @override
  Widget build(BuildContext context) {
    final insights = focusInsights(history, now);
    final muted = mutedOf(context);
    final done = history.where((h) => h.completed).length;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(context),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SectionLabel('Your focus insights'),
        if (insights.isEmpty)
          Text(
              'Complete ${insightsMinSessions - done} more '
              'session${insightsMinSessions - done == 1 ? '' : 's'} to see '
              'when and how you focus best.',
              style: AppText.bodySmall.copyWith(color: muted))
        else
          for (final (i, insight) in insights.indexed) ...[
            if (i > 0) const SizedBox(height: 12),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              insight.kind == InsightKind.tip
                  // The tip is lit like a lamp; the others are plain.
                  ? PhosphorIcon(_icons[insight.kind]!,
                      size: 20,
                      color: Theme.of(context).colorScheme.onSurface,
                      duotoneSecondaryColor: AppColors.lamp,
                      duotoneSecondaryOpacity: 1)
                  : PhosphorIcon(_icons[insight.kind]!,
                      size: 20,
                      color: Theme.of(context).colorScheme.onSurface),
              const SizedBox(width: 12),
              Expanded(child: Text(insight.text, style: AppText.bodySmall)),
            ]),
          ],
      ]),
    );
  }
}
