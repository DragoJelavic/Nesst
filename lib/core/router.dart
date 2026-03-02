import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/partner_invite_screen.dart';
import '../features/dashboard/screens/dashboard_screen.dart';
import '../features/tasks/screens/tasks_screen.dart';
import '../features/faith/screens/faith_home_screen.dart';
import '../features/faith/screens/prayer_list_screen.dart';
import '../features/faith/screens/saint_detail_screen.dart';
import '../features/settings/screens/more_screen.dart';
import 'constants.dart';
import 'strings.dart';
import 'supabase_client.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/home',
  refreshListenable: GoRouterRefreshStream(
    SupabaseConfig.client.auth.onAuthStateChange,
  ),
  redirect: (context, state) {
    final session = SupabaseConfig.client.auth.currentSession;
    final isAuthed = session != null;
    final isOnLogin = state.matchedLocation == '/login';
    final isOnInvite = state.matchedLocation == '/partner-invite';

    if (!isAuthed && !isOnLogin) return '/login';
    if (isAuthed && isOnLogin) return '/partner-invite';
    if (!isAuthed && isOnInvite) return '/login';
    return null;
  },
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/partner-invite',
      builder: (context, state) => const PartnerInviteScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return ScaffoldWithNavBar(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const DashboardScreen(),
            routes: [
              GoRoute(
                path: 'saint',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) => const SaintDetailScreen(),
              ),
            ],
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/tasks',
            builder: (context, state) => const TasksScreen(),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/faith',
            builder: (context, state) => const FaithHomeScreen(),
            routes: [
              GoRoute(
                path: 'prayers',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) {
                  final category = state.extra as String? ?? 'daily_life';
                  return PrayerListScreen(category: category);
                },
              ),
            ],
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/more',
            builder: (context, state) => const MoreScreen(),
          ),
        ]),
      ],
    ),
  ],
);

/// Converts a Stream into a ChangeNotifier for GoRouter's refreshListenable.
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.asBroadcastStream().listen((_) {
      notifyListeners();
    });
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

class ScaffoldWithNavBar extends StatelessWidget {
  const ScaffoldWithNavBar({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.95),
          border: Border(
            top: BorderSide(color: AppColors.divider, width: 1),
          ),
        ),
        child: SafeArea(
          child: SizedBox(
            height: 56,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavTab(
                  icon: Icons.home_rounded,
                  label: S.home,
                  isSelected: navigationShell.currentIndex == 0,
                  onTap: () => navigationShell.goBranch(0),
                ),
                _NavTab(
                  icon: Icons.check_circle_outline_rounded,
                  label: S.tasks,
                  isSelected: navigationShell.currentIndex == 1,
                  onTap: () => navigationShell.goBranch(1),
                ),
                _NavTab(
                  icon: Icons.church_rounded,
                  label: S.faith,
                  isSelected: navigationShell.currentIndex == 2,
                  onTap: () => navigationShell.goBranch(2),
                  useFaithGold: true,
                ),
                _NavTab(
                  icon: Icons.more_horiz_rounded,
                  label: S.more,
                  isSelected: navigationShell.currentIndex == 3,
                  onTap: () => navigationShell.goBranch(3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.useFaithGold = false,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool useFaithGold;

  @override
  Widget build(BuildContext context) {
    final activeColor =
        useFaithGold && isSelected ? AppColors.faithGold : AppColors.accent;
    final color = isSelected ? activeColor : AppColors.gray.withValues(alpha: 0.4);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 64,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24, color: color),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
