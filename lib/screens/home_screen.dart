import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../theme/app_icons.dart';
import '../models/history_entry.dart';
import '../models/preset.dart';
import '../services/history_logic.dart';
import '../services/history_service.dart';
import '../services/streak_logic.dart';
import '../theme/app_theme.dart';
import '../theme/app_haptics.dart';
import '../widgets/custom_preset_dialog.dart';
import '../widgets/desk_scene.dart';
import '../widgets/ui.dart';
import 'history_screen.dart';
import 'main_tabs.dart';
import 'waiting_screen.dart';

/// Clears the navigation stack and shows the tabs (Home tab first).
void goHome(BuildContext context) => Navigator.pushAndRemoveUntil(
  context,
  MaterialPageRoute(builder: (_) => const MainTabs()),
  (_) => false,
);

/// Home (DESIGN.md 6 and 11): greeting + streak, one lamp hero, a row of
/// duration pills, a reserved intent row, the last session, and ONE filled
/// button. Fits one 360 x 640 screen without scrolling.
class HomeScreen extends StatefulWidget {
  final VoidCallback onOpenJourney; // switches to the Journey tab
  final Stream<List<HistoryEntry>>?
  history; // tests pass a fake; null = Firebase
  const HomeScreen({super.key, required this.onOpenJourney, this.history});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Preset _selected = presets.first;
  Preset? _custom; // last custom choice, shown inside the "Custom" pill
  late final Stream<List<HistoryEntry>> _history =
      widget.history ?? watchHistory(FirebaseAuth.instance.currentUser!.uid);

  String get _greeting {
    final h = DateTime.now().hour;
    return h < 12
        ? 'Good morning'
        : (h < 18 ? 'Good afternoon' : 'Good evening');
  }

  Future<void> _pickCustom() async {
    final p = await showCustomPresetDialog(context);
    if (p == null) return;
    setState(() {
      // Equal to a built-in preset? Then it is that preset.
      if (!presets.contains(p)) _custom = p;
      _selected = p;
    });
  }

  final _scene = GlobalKey<DeskSceneState>();

  /// The hero: the night desk (DESIGN.md 12) with my lamp out and a faint
  /// hint of a partner. "Light your lamp" pulls the chain: the lamp lights,
  /// the room warms, then the waiting screen opens with that lamp lit.
  ///
  /// Its height is flexible: it takes the space left on the screen (at least
  /// 112) and the scene sizes its lamps to fit, so Home needs no scrolling on
  /// a 360 x 640 phone. DeskScene reports no intrinsic height (see FillScroll).
  Widget _hero() {
    final p = _selected;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 112),
      child: DeskScene(
        key: _scene,
        partnerFaint: true,
        radius: 28, // hero radius
        caption: Text(
          '${p.focusMin} min focus · ${p.breakMin} min break · '
          '${p.cycles} cycle${p.cycles == 1 ? '' : 's'}',
        ),
      ),
    );
  }

  /// Switch-on moment, then the waiting screen. The lamp goes back off when
  /// the user comes back, so Home always shows an unlit lamp to light.
  Future<void> _light() async {
    await _scene.currentState?.switchOn();
    if (!mounted) return;
    await Navigator.push(context, inkRoute(WaitingScreen(preset: _selected)));
    _scene.currentState?.reset();
  }

  Widget _durations() {
    final custom = _custom;
    final customOn = custom != null && _selected == custom;
    // ONE row that scrolls sideways, so more chips never add a second line.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: 8,
        children: [
          for (final p in presets)
            _Pill(
              label: '${p.focusMin}/${p.breakMin}',
              spoken:
                  '${p.focusMin} minutes focus, ${p.breakMin} minutes break',
              selected: p == _selected,
              onTap: () => setState(() => _selected = p),
            ),
          _Pill(
            icon: AppIcons.edit,
            label: customOn
                ? '${custom.focusMin}/${custom.breakMin} ×${custom.cycles}'
                : 'Custom',
            spoken: customOn
                ? 'Custom: ${custom.focusMin} minutes focus, '
                      '${custom.breakMin} minutes break, ${custom.cycles} cycles'
                : 'Custom session length',
            selected: customOn,
            onTap: _pickCustom,
          ),
        ],
      ),
    );
  }

  /// ONE last-session row; tapping it opens Journey.
  Widget _last(List<HistoryEntry> history, DateTime now) => history.isEmpty
      ? const HairlineNote('No sessions yet')
      : GroupedList(
          title: 'Last session',
          children: [
            HistoryRow(
              history.first,
              day: dayLabel(history.first.startedAt, now),
              onTap: widget.onOpenJourney,
            ),
          ],
        );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false, // tabBottomInset keeps the button above the nav
        child: StreamBuilder<List<HistoryEntry>>(
          stream: _history,
          builder: (context, snap) {
            final history = snap.data ?? const <HistoryEntry>[];
            final now = DateTime.now();
            final streak = streakFromHistory(history, now);
            return Column(
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      // Fills the screen without scrolling when it fits (the
                      // hero absorbs the spare height); scrolls only when the
                      // text is large.
                      FillScroll(
                        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                        children: [
                          HomeHeader(greeting: _greeting, streak: streak),
                          const SizedBox(height: 16),
                          Expanded(child: _hero()),
                          const SizedBox(height: 20),
                          const SectionLabel('Session length'),
                          _durations(),
                          const SizedBox(height: 12),
                          // Reserved for the intent chips (Phase 9 item 2). Its
                          // height is already in the layout, so adding them
                          // later will not push anything off the screen.
                          const SizedBox(key: Key('intentSlot'), height: 48),
                          const SizedBox(height: 12),
                          _last(history, now),
                        ],
                      ),
                      // Paper fade above the button: scrolled content dissolves
                      // instead of being cut off mid-line.
                      const Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: 24,
                        child: PaperFade(),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    24,
                    0,
                    24,
                    tabBottomInset(context),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _light,
                      child: const Text('Light your lamp'),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Greeting + streak chip. The greeting gives way (ellipsis) so it never
/// runs into the chip; the chip only appears once there is a streak.
class HomeHeader extends StatelessWidget {
  final String greeting;
  final int streak;
  const HomeHeader({super.key, required this.greeting, required this.streak});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Flexible(
        fit: FlexFit.tight,
        child: Text(
          greeting,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.h1,
        ),
      ),
      if (streak >= 1) ...[
        const SizedBox(width: 8),
        StreakChip('$streak day streak'),
      ],
    ],
  );
}

/// Duration pill (DESIGN.md 11.4): selected = filled ink, others outlined.
class _Pill extends StatelessWidget {
  final String label;
  final String spoken;
  final bool selected;
  final VoidCallback onTap;
  final AppIcon? icon;
  const _Pill({
    required this.label,
    required this.spoken,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final fg = selected ? AppColors.star : AppColors.ink;
    return Semantics(
      button: true,
      selected: selected,
      label: spoken,
      excludeSemantics: true,
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () {
          AppHaptics.select();
          onTap();
        },
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: ShapeDecoration(
            color: selected ? AppColors.ink : AppColors.surface,
            shape: StadiumBorder(
              side: BorderSide(
                color: selected ? AppColors.ink : AppColors.mutedOnLight,
              ),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                PhosphorIcon(icon!, size: 18, color: fg),
                const SizedBox(width: 6),
              ],
              Text(label, style: AppText.label.copyWith(color: fg)),
            ],
          ),
        ),
      ),
    );
  }
}
