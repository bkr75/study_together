import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../services/auth_service.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

/// Tab Bar component: Home / History / Profile. IndexedStack keeps each tab
/// alive, so switching tabs does not restart its database listeners.
class MainTabs extends StatefulWidget {
  const MainTabs({super.key});

  @override
  State<MainTabs> createState() => _MainTabsState();
}

class _MainTabsState extends State<MainTabs> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: [
        const HomeScreen(),
        HistoryScreen(onFindPartner: () => setState(() => _index = 0)),
        const ProfileScreen(),
      ]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) {
          if (i == 2) reloadUser(); // refresh "Verified" each time Profile opens
          setState(() => _index = i);
        },
        destinations: const [
          NavigationDestination(icon: PhosphorIcon(PhosphorIconsDuotone.house), label: 'Home'),
          NavigationDestination(icon: PhosphorIcon(PhosphorIconsDuotone.clockCounterClockwise), label: 'History'),
          NavigationDestination(
              icon: PhosphorIcon(PhosphorIconsDuotone.user), label: 'Profile'),
        ],
      ),
    );
  }
}
