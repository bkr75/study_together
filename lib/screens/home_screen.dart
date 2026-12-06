import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import '../theme/app_icons.dart';
import '../models/history_entry.dart';
import '../models/preset.dart';
import '../models/session_extras.dart';
import '../services/history_logic.dart';
import '../services/history_service.dart';
import '../services/lit_logic.dart';
import '../services/lit_service.dart';
import '../services/streak_logic.dart';
import '../theme/app_theme.dart';
import '../theme/app_haptics.dart';
import '../widgets/custom_preset_dialog.dart';
import '../widgets/desk_scene.dart';
import '../widgets/ui.dart';
import 'hall_wait_screen.dart';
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
  final Stream<Map<Object?, Object?>?>? lit; // lamps lit now; tests pass a fake
  const HomeScreen(
      {super.key, required this.onOpenJourney, this.history, this.lit});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Preset _selected = presets.first;
  Preset? _custom; // last custom choice, shown inside the "Custom" pill
  // "What are you working on?" (optional). Kept on this phone until the
  // session opens; then written once to sessions/{id}/intents/{uid}.
  String? _intent;
  int _streak = 0; // my live streak, passed on to the waiting room

  /// One sideways row: a quiet "Working on" label, then the fixed intents.
  /// Tapping the chosen one again clears it (it is optional).
  Widget _intents() => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(spacing: 8, children: [
          Text('Working on',
              style: AppText.caption.copyWith(color: mutedOf(context))),
          for (final e in intentLabels.entries)
            _Pill(
              label: e.value,
              spoken: 'Working on: ${e.value}',
              selected: _intent == e.key,
              compact: true,
              onTap: () => setState(
                  () => _intent = _intent == e.key ? null : e.key),
            ),
        ]),
      );
  late final Stream<List<HistoryEntry>> _history =
      widget.history ?? watchHistory(FirebaseAuth.instance.currentUser!.uid);
  // Lamps lit now (DESIGN.md 25). A read error (e.g. rules not deployed yet)
  // just shows no note: Home must never break because of it.
  late final Stream<Map<Object?, Object?>?> _lit =
      (widget.lit ?? watchLit()).handleError((Object e) {
    debugPrint('lamps lit now not read: $e');
  });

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
  bool _lighting = false; // a pull and a button tap must not open two screens

  /// The room (DESIGN.md 13): the night desk fills the width of the screen,
  /// with my lamp out and a faint hint of a partner. Pulling the lamp's
  /// chain, tapping the lamp, or "Light your lamp" all light it, then the
  /// waiting screen opens with that lamp lit.
  ///
  /// Its height is flexible: it takes the space left on the screen (at least
  /// 112) and the scene sizes its lamps to fit, so Home needs no scrolling on
  /// a 360 x 640 phone. DeskScene reports no intrinsic height (see FillScroll).
  Widget _room(int streak) {
    final p = _selected;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 112),
      // Lamps lit now: only the count of OTHER students in a session.
      child: StreamBuilder<Map<Object?, Object?>?>(
        stream: _lit,
        builder: (context, lit) {
          // On Home I am never in a session (my entry was removed when I
          // left it), so every lamp counted is another student's.
          final n = lit.hasData || lit.connectionState == ConnectionState.active
              ? litCount(lit.data, DateTime.now().millisecondsSinceEpoch)
              : null; // not known yet: no note
          return DeskScene(
            hero: true,
            key: _scene,
            partnerFaint: true,
            myStreak: streak, // live streak: my things in the room
            onLight: _light,
            distantLamps: n ?? 0,
            wallNote: n == null
                ? null
                : Semantics(
                    label: litNote(n).replaceAll('\n', ' '),
                    excludeSemantics: true,
                    child: Text(litNote(n)),
                  ),
            caption: Text(
              '${p.focusMin} min focus · ${p.breakMin} min break · '
              '${p.cycles} cycle${p.cycles == 1 ? '' : 's'}',
            ),
          );
        },
      ),
    );
  }

  /// Switch-on moment, then the waiting screen. The lamp goes back off when
  /// the user comes back, so Home always shows an unlit lamp to light.
  Future<void> _light() async {
    if (_lighting) return;
    _lighting = true;
    await _scene.currentState?.switchOn();
    if (mounted) {
      await Navigator.push(context,
          inkRoute(WaitingScreen(
              preset: _selected, intent: _intent, streak: _streak)));
    }
    _scene.currentState?.reset();
    _lighting = false;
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

  /// ONE last-session line; tapping it opens Journey (FR4: history).
  Widget _last(List<HistoryEntry> history, DateTime now) => history.isEmpty
      ? const HairlineNote('No sessions yet')
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionLabel('Last session'),
            LastSessionLine(
              history.first,
              day: dayLabel(history.first.startedAt, now),
              onTap: widget.onOpenJourney,
            ),
          ],
        );

  @override
  Widget build(BuildContext context) {
    // Home is the room at night (DESIGN.md 13): ink theme, light status bar.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // The desk reaches the bottom edge here, so the bar takes its colour.
      value: inkSystemBars.copyWith(
        systemNavigationBarColor: AppColors.inkRaised,
      ),
      child: Theme(
        data: inkTheme(),
        child: Scaffold(
          body: SafeArea(
            bottom: false, // tabBottomInset keeps the button above the nav
            child: StreamBuilder<List<HistoryEntry>>(
              stream: _history,
              builder: (context, snap) {
                final history = snap.data ?? const <HistoryEntry>[];
                final now = DateTime.now();
                final streak = streakFromHistory(history, now);
                _streak = streak; // remembered for the waiting screen (no rebuild)
                return Column(
                  children: [
                    Expanded(
                      child: Stack(
                        children: [
                          // Fills the screen without scrolling when it fits
                          // (the room absorbs the spare height); scrolls only
                          // when the text is large.
                          FillScroll(
                            padding: EdgeInsets.zero,
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                                child: HomeHeader(
                                    greeting: _greeting, streak: streak),
                              ),
                              // Edge to edge: the room is the screen.
                              Expanded(child: _room(streak)),
                              // The desk surface continues under the controls:
                              // they sit ON the desk, in front of the lamps.
                              ColoredBox(
                                color: AppColors.inkRaised,
                                child: Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(24, 4, 24, 24),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      const SectionLabel('Session length'),
                                      _durations(),
                                      const SizedBox(height: 12),
                                      // The intent chips, in the 48 px row that
                                      // was reserved for them (DESIGN.md 16).
                                      SizedBox(
                                          key: const Key('intentSlot'),
                                          height: 48,
                                          child: _intents()),
                                      const SizedBox(height: 12),
                                      _last(history, now),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          // Desk-coloured fade above the button: scrolled
                          // content dissolves instead of being cut mid-line.
                          const Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            height: 24,
                            child: IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Color(0x002A3156), // inkRaised, clear
                                      AppColors.inkRaised,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    ColoredBox(
                      color: AppColors.inkRaised,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          24,
                          0,
                          24,
                          tabBottomInset(context),
                        ),
                        // The main button, and a quiet second way to study:
                        // a hall of three (Phase 12.3), same length chosen above.
                        child: Row(children: [
                          Expanded(
                            child: FilledButton(
                              onPressed: _light,
                              child: const Text('Light your lamp'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Semantics(
                            button: true,
                            label: 'Study hall: three students, one session',
                            excludeSemantics: true,
                            child: OutlinedButton.icon(
                              icon: const PhosphorIcon(AppIcons.hall, size: 20),
                              label: const Text('Hall'),
                              onPressed: () => Navigator.push(
                                  context,
                                  inkRoute(HallWaitScreen(preset: _selected))),
                            ),
                          ),
                        ]),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// The last session as one quiet line on the desk: result icon (shape AND
/// colour differ, so colour is never the only signal), "25 / 5 session",
/// "Today · 10:42", the result word, and a chevron. At least 56 dp tall.
class LastSessionLine extends StatelessWidget {
  final HistoryEntry entry;
  final String day;
  final VoidCallback? onTap;
  const LastSessionLine(this.entry,
      {super.key, required this.day, this.onTap});

  String _two(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final h = entry;
    final custom = h.presetId.startsWith('c');
    final muted = mutedOf(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Row(children: [
          PhosphorIcon(
            h.completed ? AppIcons.done : AppIcons.cancel,
            size: 22,
            color: h.completed ? AppColors.success : muted,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${custom ? 'Custom ' : ''}${h.focusMin} / ${h.breakMin} session',
                  style: AppText.bodyLarge,
                ),
                Text(
                  '$day · ${_two(h.startedAt.hour)}:${_two(h.startedAt.minute)}'
                  ' · ${h.completed ? 'Completed' : 'Ended early'}',
                  style: AppText.bodySmall.copyWith(color: muted),
                ),
              ],
            ),
          ),
          PhosphorIcon(AppIcons.chevron, size: 18, color: muted),
        ]),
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

/// Duration pill (DESIGN.md 11.4, on the desk since 13): selected = lamp
/// fill, others outlined.
class _Pill extends StatelessWidget {
  final String label;
  final String spoken;
  final bool selected;
  final VoidCallback onTap;
  final AppIcon? icon;
  final bool compact; // intent chips: 36 px to look, still a 48 px target
  const _Pill({
    required this.label,
    required this.spoken,
    required this.selected,
    required this.onTap,
    this.icon,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    // On the desk (ink): selected = lamp fill with ink text (8.5:1), others
    // outlined with star text. Selected also differs by fill, not colour only.
    final fg = selected ? AppColors.ink : AppColors.star;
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
          alignment: Alignment.center,
          child: Container(
          height: compact ? 36 : 48,
          padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 18),
          decoration: ShapeDecoration(
            color: selected ? AppColors.lamp : Colors.transparent,
            shape: StadiumBorder(
              side: BorderSide(
                color: selected ? AppColors.lamp : AppColors.mutedOnDark,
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
      ),
    );
  }
}
