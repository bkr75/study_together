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
import '../widgets/lamp.dart';
import '../widgets/ui.dart';
import 'history_screen.dart';
import 'main_tabs.dart';
import 'waiting_screen.dart';

/// Clears the navigation stack and shows the tabs (Home tab first).
void goHome(BuildContext context) => Navigator.pushAndRemoveUntil(
    context, MaterialPageRoute(builder: (_) => const MainTabs()), (_) => false);

/// Home (DESIGN.md 6 and 11): greeting + streak, one lamp hero, a row of
/// duration pills, a reserved intent row, the last session, and ONE filled
/// button. Fits one 360 x 640 screen without scrolling.
class HomeScreen extends StatefulWidget {
  final VoidCallback onOpenJourney; // switches to the Journey tab
  final Stream<List<HistoryEntry>>? history; // tests pass a fake; null = Firebase
  const HomeScreen({super.key, required this.onOpenJourney, this.history});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Preset _selected = presets.first;
  Preset? _custom; // last custom choice, shown inside the "Custom" pill
  late final Stream<List<HistoryEntry>> _history = widget.history ??
      watchHistory(FirebaseAuth.instance.currentUser!.uid);

  String get _greeting {
    final h = DateTime.now().hour;
    return h < 12 ? 'Good morning' : (h < 18 ? 'Good afternoon' : 'Good evening');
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

  /// The hero: an ink "night table" with my lamp and a faint partner lamp,
  /// both unlit, under a few static stars. The filled button below lights
  /// mine (= starts looking for a partner). Nothing here animates.
  ///
  /// Its height is flexible: it takes the space left on the screen (at least
  /// 112) and its content shrinks to fit, so Home needs no scrolling on a
  /// 360 x 640 phone. Only a Positioned child is in the Stack, so the hero
  /// reports no height of its own to the layout (see FillScroll).
  Widget _hero() {
    final p = _selected;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 112),
      child: Stack(children: [
        Positioned.fill(
          child: Theme(
            data: inkTheme(),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.ink,
                borderRadius: BorderRadius.circular(28), // hero radius
              ),
              child: CustomPaint(
                painter: const _StarsPainter(),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown, // never larger, smaller if needed
                    child: _heroContent(p),
                  ),
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _heroContent(Preset p) => Column(mainAxisSize: MainAxisSize.min, children: [
          Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Fixed widths: 104 + 24 + 88 fits the 232 px hero at 320.
                  const SizedBox(
                    width: 104,
                    child: LampWidget(
                        state: null, isMine: true, label: 'Your lamp', size: 88),
                  ),
                  const SizedBox(width: 24),
                  // Decoration only: a screen reader hears "Your lamp, out".
                  const ExcludeSemantics(
                    child: SizedBox(
                      width: 88,
                      child: Opacity(
                        opacity: 0.45,
                        child: LampWidget(
                            state: null,
                            isMine: false,
                            label: 'Partner',
                            size: 72),
                      ),
                    ),
                  ),
                ],
          ),
          const SizedBox(height: 8),
          Text(
              '${p.focusMin} min focus · ${p.breakMin} min break · '
              '${p.cycles} cycle${p.cycles == 1 ? '' : 's'}',
              textAlign: TextAlign.center,
              style: AppText.bodySmall.copyWith(color: AppColors.mutedOnDark)),
        ]);

  Widget _durations() {
    final custom = _custom;
    final customOn = custom != null && _selected == custom;
    // ONE row that scrolls sideways, so more chips never add a second line.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(spacing: 8, children: [
      for (final p in presets)
        _Pill(
          label: '${p.focusMin}/${p.breakMin}',
          spoken: '${p.focusMin} minutes focus, ${p.breakMin} minutes break',
          selected: p == _selected,
          onTap: () => setState(() => _selected = p),
        ),
      _Pill(
        icon: PhosphorIconsDuotone.pencilSimple,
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
    ]));
  }

  /// ONE last-session row; tapping it opens Journey.
  Widget _last(List<HistoryEntry> history, DateTime now) => history.isEmpty
      ? const HairlineNote('No sessions yet')
      : GroupedList(title: 'Last session', children: [
          HistoryRow(history.first,
              day: dayLabel(history.first.startedAt, now),
              onTap: widget.onOpenJourney),
        ]);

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
            return Column(children: [
              Expanded(
                child: Stack(children: [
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
                      left: 0, right: 0, bottom: 0, height: 24,
                      child: PaperFade()),
                ]),
              ),
              Padding(
                padding:
                    EdgeInsets.fromLTRB(24, 0, 24, tabBottomInset(context)),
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

/// Seven very faint, fixed star dots behind the hero lamps (no animation).
/// Positions are fractions of the box, so they fit any phone width.
class _StarsPainter extends CustomPainter {
  const _StarsPainter();

  static const _stars = [
    (0.06, 0.10, 1.4), (0.22, 0.30, 1.0), (0.38, 0.06, 1.2),
    (0.64, 0.14, 1.0), (0.80, 0.04, 1.4), (0.93, 0.34, 1.1),
    (0.12, 0.55, 1.0),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.star.withValues(alpha: 0.22);
    for (final (x, y, r) in _stars) {
      canvas.drawCircle(Offset(x * size.width, y * size.height), r, paint);
    }
  }

  @override
  bool shouldRepaint(_StarsPainter oldDelegate) => false;
}

/// Greeting + streak chip. The greeting gives way (ellipsis) so it never
/// runs into the chip; the chip only appears once there is a streak.
class HomeHeader extends StatelessWidget {
  final String greeting;
  final int streak;
  const HomeHeader({super.key, required this.greeting, required this.streak});

  @override
  Widget build(BuildContext context) => Row(children: [
        Flexible(
          fit: FlexFit.tight,
          child: Text(greeting,
              maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.h1),
        ),
        if (streak >= 1) ...[
          const SizedBox(width: 8),
          StreakChip('$streak day streak'),
        ],
      ]);
}

/// Duration pill (DESIGN.md 11.4): selected = filled ink, others outlined.
class _Pill extends StatelessWidget {
  final String label;
  final String spoken;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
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
        onTap: onTap,
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: ShapeDecoration(
            color: selected ? AppColors.ink : AppColors.surface,
            shape: StadiumBorder(
              side: BorderSide(
                  color: selected ? AppColors.ink : AppColors.mutedOnLight),
            ),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (icon != null) ...[
              PhosphorIcon(icon!, size: 18, color: fg),
              const SizedBox(width: 6),
            ],
            Text(label, style: AppText.label.copyWith(color: fg)),
          ]),
        ),
      ),
    );
  }
}
