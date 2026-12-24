import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';

/// Shown while the session and preferences are restored.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: scheme.primary,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lunch_dining_rounded, size: 72, color: scheme.onPrimary),
            const SizedBox(height: 16),
            Text(
              context.l10n.appName,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: scheme.onPrimary, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 32),
            SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: scheme.onPrimary)),
          ],
        ),
      ),
    );
  }
}
