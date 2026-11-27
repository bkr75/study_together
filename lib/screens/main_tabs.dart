import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import '../theme/app_icons.dart';
import '../services/auth_service.dart';
import '../services/motion_settings.dart';
import '../theme/app_theme.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

/// The three tabs: Home / Journey / Profile. IndexedStack keeps each tab
/// alive, so switching tabs does not restart its database listeners.
class MainTabs extends StatefulWidget {
  const MainTabs({super.key});

  @override
  State<MainTabs> createState() => _MainTabsState();
}

class _MainTabsState extends State<MainTabs> {
  int _index = 0;

  void _select(int i) {
    if (i == 2) reloadUser(); // refresh "Verified" each time Profile opens
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    return TabsFrame(
      index: _index,
      onSelect: _select,
      child: IndexedStack(index: _index, children: [
        HomeScreen(onOpenJourney: () => _select(1)),
        HistoryScreen(onFindPartner: () => _select(0)),
        const ProfileScreen(),
      ]),
    );
  }
}

/// The tab body with the floating [PillNav] over it. extendBody lets the
/// page show around the pill; Scaffold then reports the nav's height
/// (safe-area inset included) as bottom padding, which [tabBottomInset] uses.
class TabsFrame extends StatelessWidget {
  final int index;
  final ValueChanged<int> onSelect;
  final Widget child;
  const TabsFrame(
      {super.key,
      required this.index,
      required this.onSelect,
      required this.child});

  @override
  Widget build(BuildContext context) => Scaffold(
        extendBody: true,
        body: child,
        bottomNavigationBar: PillNav(index: index, onSelect: onSelect),
      );
}

/// Floating pill bottom navigation (DESIGN.md 11.2): inset from the edges,
/// soft shadow, icons only. Each icon still has a screen-reader label and a
/// long-press tooltip, and the active tab has a soft lamp-tinted pill.
class PillNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onSelect;
  const PillNav({super.key, required this.index, required this.onSelect});

  static const _items = [
    (AppIcons.home, 'Home'),
    (AppIcons.journey, 'Journey'),
    (AppIcons.profile, 'Profile'),
  ];

  static const pillKey = Key('pillNav'); // the pill itself (tests measure it)

  @override
  Widget build(BuildContext context) {
    // All three tabs are night pages (DESIGN.md 13-14). On Home the pill sits
    // on the desk (inkRaised), so it is ink; on Journey and Profile the page
    // is ink, so the pill is the raised ink. Star / muted icons either way.
    final onDesk = index == 0;
    final page = onDesk ? AppColors.inkRaised : AppColors.ink;
    final pillColor = onDesk ? AppColors.ink : AppColors.inkRaised;
    return DecoratedBox(
    // Page-coloured fade behind the pill: content scrolling under it
    // dissolves towards the page. It stays partly see-through (70%), so the
    // glass pill has something to blur (DESIGN.md 19).
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [page.withValues(alpha: 0), page.withValues(alpha: glassFade)],
      ),
    ),
    child: SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(32, 4, 32, 12),
      // Frosted glass (DESIGN.md 19): what scrolls behind the pill is
      // blurred and tinted, with a faint light edge along the top. The one
      // BackdropFilter in the app, kept small for slower phones.
      child: ClipRRect(
        key: pillKey,
        borderRadius: BorderRadius.circular(999),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.lineOnDark),
          // A tinted glass (60%) that is a touch lighter at the top edge.
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.alphaBlend(AppColors.star.withValues(alpha: 0.08),
                  pillColor.withValues(alpha: 0.6)),
              pillColor.withValues(alpha: 0.6),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (final (i, (icon, label)) in _items.indexed)
                Semantics(
                  button: true,
                  selected: i == index,
                  label: '$label tab',
                  excludeSemantics: true,
                  child: Tooltip(
                    message: label,
                    excludeFromSemantics: true, // the label above says it once
                    child: InkWell(
                      customBorder: const StadiumBorder(),
                      onTap: () => onSelect(i),
                      child: AnimatedContainer(
                        duration: animationsOn(context)
                            ? const Duration(milliseconds: 200)
                            : Duration.zero,
                        curve: Curves.easeOut,
                        width: 64,
                        height: 48, // 48 dp touch target
                        decoration: BoxDecoration(
                          color: i == index
                              ? AppColors.lampSoft
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Center(
                          child: PhosphorIcon(
                            icon,
                            color: i == index
                                ? AppColors.star
                                : AppColors.mutedOnDark,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
        ),
      ),
    ),
    ),
  );
  }
}

/// How opaque the page fade behind the glass pill gets at the bottom.
const glassFade = 0.7;
