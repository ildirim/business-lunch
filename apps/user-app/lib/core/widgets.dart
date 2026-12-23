import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'session.dart';

/// Loading, failure with retry, or content. Pull down to reload.
class AsyncList<T> extends StatelessWidget {
  const AsyncList({
    super.key,
    required this.value,
    required this.onRefresh,
    required this.emptyText,
    required this.itemBuilder,
    this.header,
  });

  final AsyncValue<List<T>> value;
  final Future<void> Function() onRefresh;
  final String emptyText;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final items = value.value;
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          ?header,
          if (value.hasError && !value.isLoading)
            FailureView(message: '${value.error}', onRetry: onRefresh)
          else if (items == null)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Text(emptyText, textAlign: TextAlign.center),
            )
          else
            for (final item in items) itemBuilder(context, item),
        ],
      ),
    );
  }
}

class FailureView extends StatelessWidget {
  const FailureView({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    ),
  );
}

/// Shown while the saved session is checked.
class StartupScreen extends ConsumerWidget {
  const StartupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: ref.watch(sessionProvider) is SessionOffline
        ? FailureView(
            message: 'The server cannot be reached. Check your connection.',
            onRetry: ref.read(sessionProvider.notifier).restore,
          )
        : const Center(child: CircularProgressIndicator()),
  );
}

String formatDateTime(DateTime utc) {
  final t = utc.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${t.year}-${two(t.month)}-${two(t.day)} ${two(t.hour)}:${two(t.minute)}';
}
