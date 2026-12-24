import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Failed requests are surfaced with a retry action instead of being retried silently.
  runApp(ProviderScope(retry: (_, _) => null, child: const BusinessLunchApp()));
}
