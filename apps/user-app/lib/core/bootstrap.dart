import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'api_client.dart';
import 'api_exception.dart';
import 'config.dart';
import 'session.dart';
import 'session_store.dart';

/// Starts the app with real storage and networking.
void bootstrap({required String realm, required Widget app}) {
  WidgetsFlutterBinding.ensureInitialized();
  final api = ApiClient(
    baseUrl: AppConfig.fromEnvironment().apiBaseUrl,
    realm: realm,
    store: SecureSessionStore(),
  );
  runApp(
    ProviderScope(
      overrides: [apiClientProvider.overrideWithValue(api)],
      retry: retryUnlessRefused,
      child: app,
    ),
  );
}

/// Repeats loads that failed for lack of network, twice. Refusals are final.
Duration? retryUnlessRefused(int count, Object error) =>
    count >= 2 || error is! ApiException || error.isRefusal ? null : Duration(seconds: count + 1);

/// Sends people to `/login`, `/startup` or into the app, depending on the session.
GoRouter createRouter(Ref ref, {required List<RouteBase> routes, Set<String> open = const {}}) {
  final session = ValueNotifier(ref.read(sessionProvider));
  ref.listen(sessionProvider, (_, next) => session.value = next);
  final router = GoRouter(
    initialLocation: '/startup',
    refreshListenable: session,
    redirect: (context, state) {
      final location = state.matchedLocation;
      final isOutside = location == '/login' || location == '/startup' || open.contains(location);
      return switch (session.value) {
        SessionLoading() || SessionOffline() => location == '/startup' ? null : '/startup',
        SignedOut() => location == '/login' || open.contains(location) ? null : '/login',
        SignedIn() => isOutside ? '/' : null,
      };
    },
    routes: routes,
  );
  ref.onDispose(() {
    router.dispose();
    session.dispose();
  });
  return router;
}
