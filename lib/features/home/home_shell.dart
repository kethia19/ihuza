import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../models/app_user.dart';
import '../../providers/startup_providers.dart';
import '../applications/my_applications_screen.dart';
import '../messages/conversations_screen.dart';
import '../profile/profile_screen.dart';
import '../startup/applicants_screen.dart';
import '../startup/startup_dashboard_screen.dart';
import 'discovery_screen.dart';

/// Root navigation after login. The tab set is chosen by role, so students and
/// startup admins get entirely different journeys from the same shell.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key, required this.user});

  final AppUser user;

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final isStudent = widget.user.isStudent;

    final (pages, items) = isStudent
        ? _studentTabs()
        : _startupTabs(ref);

    // Guard against an out-of-range index if the role/tab set changes.
    final safeIndex = _index.clamp(0, pages.length - 1);

    return Scaffold(
      body: IndexedStack(index: safeIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: safeIndex,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: items,
      ),
    );
  }

  (List<Widget>, List<NavigationDestination>) _studentTabs() {
    return (
      const [
        DiscoveryScreen(),
        MyApplicationsScreen(),
        ConversationsScreen(),
        ProfileScreen(),
      ],
      const [
        NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home'),
        NavigationDestination(
            icon: Icon(Icons.description_outlined),
            selectedIcon: Icon(Icons.description_rounded),
            label: 'Applications'),
        NavigationDestination(
            icon: Icon(Icons.forum_outlined),
            selectedIcon: Icon(Icons.forum_rounded),
            label: 'Messages'),
        NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile'),
      ],
    );
  }

  (List<Widget>, List<NavigationDestination>) _startupTabs(WidgetRef ref) {
    // Applicants tab needs the startup id; read it from the live provider.
    final startupId = ref.watch(myStartupProvider).asData?.value?.id;
    return (
      [
        const StartupDashboardScreen(),
        startupId == null
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary))
            : ApplicantsScreen(startupId: startupId),
        const ConversationsScreen(),
        const ProfileScreen(),
      ],
      const [
        NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Dashboard'),
        NavigationDestination(
            icon: Icon(Icons.people_outline_rounded),
            selectedIcon: Icon(Icons.people_rounded),
            label: 'Applicants'),
        NavigationDestination(
            icon: Icon(Icons.forum_outlined),
            selectedIcon: Icon(Icons.forum_rounded),
            label: 'Messages'),
        NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile'),
      ],
    );
  }
}
