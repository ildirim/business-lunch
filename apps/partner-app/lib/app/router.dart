import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n/l10n.dart';
import '../features/auth/application/session_controller.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/password_reset_screens.dart';
import '../features/auth/presentation/splash_screen.dart';
import '../features/branches/presentation/branch_select_screen.dart';
import '../features/branches/presentation/branches_screen.dart';
import '../features/branches/presentation/menus_screen.dart';
import '../features/dashboard/presentation/dashboard_screen.dart';
import '../features/history/presentation/history_screen.dart';
import '../features/notifications/presentation/notifications_screen.dart';
import '../features/scanner/presentation/scanner_screen.dart';
import '../features/settings/presentation/more_screen.dart';
import '../features/staff/presentation/staff_screens.dart';
import '../features/statistics/presentation/statistics_screen.dart';

const _publicRoutes = {'/login', '/forgot-password', '/reset-password'};

/// Where the app must be, given the session (null: stay).
String? redirectFor({required SessionStatus status, required String location}) {
  switch (status) {
    case SessionStatus.unknown:
      return location == '/splash' ? null : '/splash';
    case SessionStatus.signedOut:
      return _publicRoutes.contains(location) ? null : '/login';
    case SessionStatus.needsBranch:
      return location == '/select-branch' ? null : '/select-branch';
    case SessionStatus.ready:
      if (location == '/splash' || location == '/select-branch' || _publicRoutes.contains(location)) return '/home';
      return null;
  }
}

final _rootKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(sessionControllerProvider.select((s) => s.status), (_, _) => refresh.value++);

  GoRoute page(String path, Widget Function(GoRouterState s) build, {List<RouteBase> routes = const []}) =>
      GoRoute(path: path, parentNavigatorKey: _rootKey, builder: (_, s) => build(s), routes: routes);

  final router = GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) => redirectFor(status: ref.read(sessionControllerProvider).status, location: state.matchedLocation),
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/forgot-password', builder: (_, _) => const ForgotPasswordScreen()),
      GoRoute(path: '/reset-password', builder: (_, _) => const ResetPasswordScreen()),
      GoRoute(path: '/select-branch', builder: (_, _) => const BranchSelectScreen()),
      page('/scan', (_) => const ScannerScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/home', builder: (_, _) => const DashboardScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/history', builder: (_, _) => const HistoryScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/statistics', builder: (_, _) => const StatisticsScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/more',
                builder: (_, _) => const MoreScreen(),
                routes: [
                  page(
                    'branches',
                    (_) => const BranchesScreen(),
                    routes: [
                      page('select', (_) => const BranchSelectScreen(changing: true)),
                      page(':id', (s) => BranchDetailScreen(branchId: s.pathParameters['id']!)),
                    ],
                  ),
                  page('menus', (_) => const MenusScreen()),
                  page('staff', (_) => const StaffListScreen(), routes: [page(':id', (s) => StaffDetailScreen(staffId: s.pathParameters['id']!))]),
                  page('notifications', (_) => const NotificationsScreen()),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(),
      body: Center(child: Text(context.l10n.errNotFound)),
    ),
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});

class _AppShell extends StatelessWidget {
  const _AppShell({required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: shell,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton.large(
        key: const Key('nav.scan'),
        tooltip: l.navScan,
        onPressed: () => unawaited(context.push('/scan')),
        child: const Icon(Icons.qr_code_scanner_rounded, size: 40),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.dashboard_outlined), selectedIcon: const Icon(Icons.dashboard), label: l.navHome),
          NavigationDestination(icon: const Icon(Icons.receipt_long_outlined), selectedIcon: const Icon(Icons.receipt_long), label: l.navHistory),
          NavigationDestination(icon: const Icon(Icons.insights_outlined), selectedIcon: const Icon(Icons.insights), label: l.navStatistics),
          NavigationDestination(icon: const Icon(Icons.menu), selectedIcon: const Icon(Icons.menu_open), label: l.navMore),
        ],
      ),
    );
  }
}
