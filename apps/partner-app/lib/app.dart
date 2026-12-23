import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/bootstrap.dart';
import 'core/session.dart';
import 'core/tabbed_home.dart';
import 'core/widgets.dart';
import 'features/auth/login_screen.dart';
import 'features/history/history_tab.dart';
import 'features/menus/menus_tab.dart';
import 'features/scan/scan_tab.dart';
import 'features/settlements/settlements_tab.dart';

final routerProvider = Provider<GoRouter>(
  (ref) => createRouter(
    ref,
    routes: [
      GoRoute(path: '/startup', builder: (_, _) => const StartupScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/', builder: (_, _) => const _Home()),
    ],
  ),
);

class _Home extends ConsumerWidget {
  const _Home();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    return TabbedHome(
      tabs: [
        (label: 'Scan', icon: Icons.qr_code_scanner, view: const ScanTab()),
        (label: 'History', icon: Icons.history, view: const HistoryTab()),
        (label: 'Menus', icon: Icons.restaurant_menu, view: const MenusTab()),
        if (session is SignedIn && session.profile.canSeePayouts)
          (label: 'Payouts', icon: Icons.payments_outlined, view: const SettlementsTab()),
      ],
    );
  }
}

class PartnerApp extends ConsumerWidget {
  const PartnerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    title: 'Business Lunch Partner',
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo)),
    darkTheme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo, brightness: Brightness.dark),
    ),
    routerConfig: ref.watch(routerProvider),
  );
}
