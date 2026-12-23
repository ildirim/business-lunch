import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/bootstrap.dart';
import 'core/tabbed_home.dart';
import 'core/widgets.dart';
import 'features/auth/auth_screens.dart';
import 'features/history/history_tab.dart';
import 'features/lunch/lunch_tab.dart';
import 'features/messages/messages_tab.dart';
import 'features/plans/plans_tab.dart';
import 'features/qr/qr_screen.dart';

const _home = TabbedHome(
  tabs: [
    (label: 'Lunch', icon: Icons.restaurant, view: LunchTab()),
    (label: 'History', icon: Icons.history, view: HistoryTab()),
    (label: 'Plans', icon: Icons.card_membership, view: PlansTab()),
    (label: 'Messages', icon: Icons.mail_outline, view: MessagesTab()),
  ],
);

final routerProvider = Provider<GoRouter>(
  (ref) => createRouter(
    ref,
    open: {'/register'},
    routes: [
      GoRoute(path: '/startup', builder: (_, _) => const StartupScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
      GoRoute(path: '/', builder: (_, _) => _home),
      GoRoute(
        path: '/qr/:menuId',
        builder: (_, state) => QrScreen(menuId: state.pathParameters['menuId']!),
      ),
    ],
  ),
);

class UserApp extends ConsumerWidget {
  const UserApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    title: 'Business Lunch',
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.green)),
    darkTheme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.green, brightness: Brightness.dark),
    ),
    routerConfig: ref.watch(routerProvider),
  );
}
