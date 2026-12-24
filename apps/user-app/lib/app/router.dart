import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n/l10n.dart';
import '../core/l10n/locale_controller.dart';
import '../features/auth/application/session_controller.dart';
import '../features/auth/presentation/device_binding_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/onboarding_screen.dart';
import '../features/auth/presentation/password_reset_screens.dart';
import '../features/auth/presentation/register_screen.dart';
import '../features/auth/presentation/splash_screen.dart';
import '../features/auth/presentation/verify_screen.dart';
import '../features/discovery/presentation/branch_screen.dart';
import '../features/discovery/presentation/discovery_screen.dart';
import '../features/discovery/presentation/menu_screen.dart';
import '../features/discovery/presentation/restaurant_screen.dart';
import '../features/history/presentation/history_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/profile/presentation/devices_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/profile/presentation/security_screen.dart';
import '../features/qr/presentation/qr_screen.dart';
import '../features/subscriptions/presentation/checkout_screen.dart';
import '../features/subscriptions/presentation/compare_plans_screen.dart';
import '../features/subscriptions/presentation/payment_status_screen.dart';
import '../features/subscriptions/presentation/plan_detail_screen.dart';
import '../features/subscriptions/presentation/plans_screen.dart';
import '../features/subscriptions/presentation/subscription_history_screen.dart';

const _publicRoutes = {'/login', '/register', '/forgot-password', '/reset-password'};

/// Where the app must be, given session + onboarding state (null: stay).
String? redirectFor({required SessionStatus status, required bool? onboardingDone, required String location}) {
  if (status == SessionStatus.unknown || onboardingDone == null) return location == '/splash' ? null : '/splash';
  if (status == SessionStatus.signedOut) {
    if (_publicRoutes.contains(location)) return null;
    if (onboardingDone == false) return location == '/onboarding' ? null : '/onboarding';
    return '/login';
  }
  if (status == SessionStatus.deviceRequired) return location == '/device' ? null : '/device';
  // Signed in on the bound device.
  if (location == '/splash' || location == '/onboarding' || location == '/device' || _publicRoutes.contains(location)) return '/home';
  return null;
}

final _rootKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(sessionControllerProvider.select((s) => s.status), (_, _) => refresh.value++);
  ref.listen(onboardingControllerProvider, (_, _) => refresh.value++);

  GoRoute page(String path, Widget Function(GoRouterState s) build, {List<RouteBase> routes = const []}) =>
      GoRoute(path: path, parentNavigatorKey: _rootKey, builder: (_, s) => build(s), routes: routes);

  final router = GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) => redirectFor(
      status: ref.read(sessionControllerProvider).status,
      onboardingDone: ref.read(onboardingControllerProvider),
      location: state.matchedLocation,
    ),
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
      GoRoute(
        path: '/forgot-password',
        builder: (_, s) => ForgotPasswordScreen(initialLogin: s.uri.queryParameters['login']),
      ),
      GoRoute(
        path: '/reset-password',
        builder: (_, s) => ResetPasswordScreen(token: s.uri.queryParameters['token']),
      ),
      GoRoute(
        path: '/device',
        builder: (_, _) => const DeviceBindingScreen(),
        routes: [GoRoute(path: 'rebind', builder: (_, _) => const DeviceBindingScreen(voluntary: true))],
      ),
      page('/verify/:channel', (s) => VerifyScreen(channel: s.pathParameters['channel']!)),
      page('/restaurants/:id', (s) => RestaurantScreen(restaurantId: s.pathParameters['id']!)),
      page('/branches/:id', (s) => BranchScreen(branchId: s.pathParameters['id']!)),
      page('/menus/:id', (s) => MenuScreen(menuId: s.pathParameters['id']!, branchId: s.uri.queryParameters['branchId'])),
      page('/qr', (s) => QrScreen(branchId: s.uri.queryParameters['branchId'] ?? '', menuId: s.uri.queryParameters['menuId'] ?? '')),
      page('/payments/:id', (s) => PaymentStatusScreen(paymentId: s.pathParameters['id']!)),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/home', builder: (_, _) => const HomeScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/discover', builder: (_, _) => const DiscoveryScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/plans',
                builder: (_, _) => const PlansScreen(),
                routes: [
                  page('history', (_) => const SubscriptionHistoryScreen()),
                  page('compare', (s) => ComparePlansScreen(ids: s.uri.queryParameters['ids'] ?? '')),
                  page(
                    ':id',
                    (s) => PlanDetailScreen(planId: s.pathParameters['id']!),
                    routes: [page('checkout', (s) => CheckoutScreen(planId: s.pathParameters['id']!))],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/history', builder: (_, _) => const HistoryScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (_, _) => const ProfileScreen(),
                routes: [
                  page('edit', (_) => const EditProfileScreen()),
                  page('devices', (_) => const DevicesScreen()),
                  page('security', (_) => const SecurityScreen()),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(),
      body: Center(child: Text(context.l10n.errorNotFound)),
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
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home_rounded), label: l.navHome),
          NavigationDestination(icon: const Icon(Icons.restaurant_outlined), selectedIcon: const Icon(Icons.restaurant), label: l.navDiscover),
          NavigationDestination(icon: const Icon(Icons.card_membership_outlined), selectedIcon: const Icon(Icons.card_membership), label: l.navPlans),
          NavigationDestination(icon: const Icon(Icons.receipt_long_outlined), selectedIcon: const Icon(Icons.receipt_long), label: l.navHistory),
          NavigationDestination(icon: const Icon(Icons.person_outline), selectedIcon: const Icon(Icons.person), label: l.navProfile),
        ],
      ),
    );
  }
}
