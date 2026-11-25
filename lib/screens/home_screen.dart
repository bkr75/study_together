import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../models/history_entry.dart';
import '../models/preset.dart';
import '../services/history_logic.dart';
import '../services/history_service.dart';
import '../services/streak_logic.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_preset_dialog.dart';
import '../widgets/ui.dart';
import 'history_screen.dart';
import 'main_tabs.dart';
import 'waiting_screen.dart';

/// Clears the navigation stack and shows the tabs (Home tab first).
void goHome(BuildContext context) => Navigator.pushAndRemoveUntil(
    context, MaterialPageRoute(builder: (_) => const MainTabs()), (_) => false);

/// Figma frames 08 "Home" and 26 "Home – first launch".
class HomeScreen extends StatefulWidget {
  final VoidCallback onOpenJourney; // switches to the Journey tab
  const HomeScreen({super.key, required this.onOpenJourney});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Preset _selected = presets.first;
  Preset? _custom; // last custom choice, shown as an extra card
  late final Stream<List<HistoryEntry>> _history =
      watchHistory(FirebaseAuth.instance.currentUser!.uid);

  String get _greeting {
    final h = DateTime.now().hour;
    return h < 12 ? 'Good morning' : (h < 18 ? 'Good afternoon' : 'Good evening');
  }

  /// Preset card (selected = soft lamp tint, ink border, filled dot).
  Widget _presetCard(Preset p) {
    final on = p == _selected;
    final custom = p.id.startsWith('c');
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        selected: on,
        button: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => setState(() => _selected = p),
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: on ? AppColors.lampSoft : AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: on ? AppColors.ink : AppColors.line,
                  width: on ? 2 : 1.5),
            ),
            child: Row(children: [
              IconTile(PhosphorIconsDuotone.clock,
                  size: 44,
                  radius: 12,
                  background: on ? AppColors.ink : AppColors.lampSoft,
                  color: on ? AppColors.star : AppColors.ink),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${custom ? 'Custom ' : ''}${p.focusMin} / ${p.breakMin}',
                      style: AppText.bodyLarge),
                  Text(
                      '${p.focusMin} min focus · ${p.breakMin} min break · '
                      '${p.cycles} cycle${p.cycles == 1 ? '' : 's'}',
                      style: AppText.bodySmall.copyWith(color: AppColors.mutedOnLight)),
                ]),
              ),
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: on ? AppColors.ink : AppColors.surface,
                  border: Border.all(
                      // mutedOnLight, not line: the empty dot needs 3:1.
                      color: on ? AppColors.ink : AppColors.mutedOnLight,
                      width: 1.5),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _recent(List<HistoryEntry> history) {
    final now = DateTime.now();
    if (history.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: cardDecoration(context),
        child: Row(children: [
          const PhosphorIcon(PhosphorIconsDuotone.clock, color: AppColors.mutedOnLight),
          const SizedBox(width: 10),
          Expanded(
            child: Text('No sessions yet. Your first one starts below.',
                style: AppText.bodySmall.copyWith(color: AppColors.mutedOnLight)),
          ),
        ]),
      );
    }
    return Column(children: [
      for (final h in history.take(3))
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: HistoryRow(h, day: dayLabel(h.startedAt, now)),
        ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: StreamBuilder<List<HistoryEntry>>(
          stream: _history,
          builder: (context, snap) {
            final history = snap.data ?? const <HistoryEntry>[];
            final streak = streakFromHistory(history, DateTime.now());
            return Column(children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                  children: [
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_greeting, style: AppText.h1),
                              Text('Ready for a focus session?',
                                  style: AppText.body
                                      .copyWith(color: AppColors.mutedOnLight)),
                            ]),
                      ),
                      StreakChip(streak == 0
                          ? 'No streak yet'
                          : '$streak day streak'),
                    ]),
                    const SizedBox(height: 16),
                    const Text('Choose a session', style: AppText.h3),
                    const SizedBox(height: 10),
                    for (final p in presets) _presetCard(p),
                    if (_custom != null) _presetCard(_custom!),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 44)),
                      onPressed: () async {
                        final p = await showCustomPresetDialog(context);
                        if (p == null) return;
                        setState(() {
                          // Equal to a built-in preset? Then it is that preset.
                          if (!presets.contains(p)) _custom = p;
                          _selected = p;
                        });
                      },
                      child: const Text('Custom...'),
                    ),
                    const SizedBox(height: 16),
                    const Text('Recent sessions', style: AppText.h3),
                    const SizedBox(height: 10),
                    _recent(history),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.push(
                        context, inkRoute(WaitingScreen(preset: _selected))),
                    child: const Text('Light your lamp'),
                  ),
                ),
              ),
            ]);
          },
        ),
      ),
    );
  }
}
