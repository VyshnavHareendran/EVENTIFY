import 'package:eventify/src/features/auth/data/app_user.dart';
import 'package:eventify/src/features/auth/data/auth_service.dart';
import 'package:eventify/src/features/admin/presentation/admin_screen.dart';
import 'package:eventify/src/features/attendance/presentation/attendance_screen.dart';
import 'package:eventify/src/features/events/presentation/events_screen.dart';
import 'package:eventify/src/features/home/presentation/home_screen.dart';
import 'package:eventify/src/features/profile/presentation/profile_screen.dart';
import 'package:flutter/material.dart';

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({
    super.key,
    required this.user,
  });

  final AppUser user;

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final destinations = _destinationsFor(widget.user);
    final selectedIndex = _index.clamp(0, destinations.length - 1).toInt();

    return Scaffold(
      appBar: AppBar(
        title: Text(destinations[selectedIndex].title),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Chip(
                avatar: const Icon(Icons.verified_user_outlined, size: 18),
                label: Text(widget.user.role.label),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: IconButton(
              tooltip: 'Sign out',
              onPressed: authService.signOut,
              icon: const Icon(Icons.logout),
            ),
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: KeyedSubtree(
          key: ValueKey(selectedIndex),
          child: destinations[selectedIndex].page,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: destinations
            .map(
              (item) => NavigationDestination(
                icon: Icon(item.icon),
                label: item.title,
              ),
            )
            .toList(),
      ),
    );
  }
}

List<_ShellDestination> _destinationsFor(AppUser user) {
  final destinations = <_ShellDestination>[
    _ShellDestination(title: 'Home', icon: Icons.dashboard_outlined, page: HomeScreen(user: user)),
    _ShellDestination(title: 'Events', icon: Icons.event_outlined, page: EventsScreen(user: user)),
  ];

  if (user.role == UserRole.staff || user.role == UserRole.admin) {
    destinations.add(
      _ShellDestination(
        title: 'Attendance',
        icon: Icons.qr_code_scanner_outlined,
        page: AttendanceScreen(user: user),
      ),
    );
  }

  if (user.role == UserRole.admin) {
    destinations.add(
      const _ShellDestination(
        title: 'Admin',
        icon: Icons.analytics_outlined,
        page: AdminScreen(),
      ),
    );
  }

  destinations.add(
    _ShellDestination(
      title: 'Profile',
      icon: Icons.person_outline,
      page: ProfileScreen(user: user),
    ),
  );

  return destinations;
}

class _ShellDestination {
  const _ShellDestination({
    required this.title,
    required this.icon,
    required this.page,
  });

  final String title;
  final IconData icon;
  final Widget page;
}
