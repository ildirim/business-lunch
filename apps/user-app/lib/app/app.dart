import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n/l10n.dart';
import '../core/l10n/locale_controller.dart';
import '../features/auth/application/session_controller.dart';
import 'router.dart';
import 'theme.dart';

class BusinessLunchApp extends ConsumerWidget {
  const BusinessLunchApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Start restoring the session immediately.
    ref.watch(sessionControllerProvider.select((s) => s.status));
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      locale: ref.watch(localeControllerProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        // material_ui ships Material strings for az/en/ru (Flutter 3.50 split Material out).
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: ref.watch(routerProvider),
    );
  }
}
