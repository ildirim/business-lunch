import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../errors/error_messages.dart';
import '../l10n/l10n.dart';
import '../providers.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.message});
  final String? message;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircularProgressIndicator(),
        if (message != null) ...[const SizedBox(height: 16), Text(message!, textAlign: TextAlign.center)],
      ],
    ),
  );
}

class EmptyView extends StatelessWidget {
  const EmptyView({super.key, required this.title, this.body, this.icon = Icons.restaurant_outlined, this.action});
  final String title;
  final String? body;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: theme.colorScheme.outline),
            const SizedBox(height: 16),
            Text(title, style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
            if (body != null) ...[
              const SizedBox(height: 8),
              Text(
                body!,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[const SizedBox(height: 20), action!],
          ],
        ),
      ),
    );
  }
}

/// Shows a mapped, localized error with the action that helps the user recover.
class ErrorView extends ConsumerWidget {
  const ErrorView({super.key, required this.error, this.onRetry, this.compact = false});
  final Object error;
  final VoidCallback? onRetry;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final described = describeError(l, error);
    final theme = Theme.of(context);
    final offline = described.code == 'NO_INTERNET';
    final button = errorActionButton(context, ref, described, onRetry: onRetry);
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(offline ? Icons.wifi_off_rounded : Icons.error_outline_rounded, size: compact ? 32 : 48, color: theme.colorScheme.error),
        const SizedBox(height: 12),
        Text(described.message, textAlign: TextAlign.center, style: theme.textTheme.bodyLarge),
        if (button != null) ...[const SizedBox(height: 16), button],
      ],
    );
    if (compact) return Padding(padding: const EdgeInsets.all(16), child: content);
    return Center(
      child: Padding(padding: const EdgeInsets.all(32), child: content),
    );
  }
}

Widget? errorActionButton(BuildContext context, WidgetRef ref, UserError error, {VoidCallback? onRetry}) {
  final l = context.l10n;
  final location = ref.read(locationServiceProvider);
  return switch (error.action) {
    ErrorAction.retry => onRetry == null ? null : OutlinedButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: Text(l.commonRetry)),
    ErrorAction.openAppSettings => OutlinedButton.icon(
      onPressed: location.openAppSettings,
      icon: const Icon(Icons.settings_outlined),
      label: Text(l.commonOpenSettings),
    ),
    ErrorAction.openLocationSettings => OutlinedButton.icon(
      onPressed: location.openLocationSettings,
      icon: const Icon(Icons.location_on_outlined),
      label: Text(l.commonOpenSettings),
    ),
    ErrorAction.choosePlan => FilledButton.tonal(onPressed: () => context.go('/plans'), child: Text(l.homeChoosePlan)),
    ErrorAction.confirmDevice => FilledButton.tonal(onPressed: () => context.push('/device/rebind'), child: Text(l.securityRebind)),
    ErrorAction.signIn || ErrorAction.none => null,
  };
}

/// Renders an [AsyncValue] with consistent loading / error states.
class AsyncBody<T> extends StatelessWidget {
  const AsyncBody({super.key, required this.value, required this.builder, this.onRetry});
  final AsyncValue<T> value;
  final Widget Function(T data) builder;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => switch (value) {
    AsyncData(:final value) => builder(value),
    AsyncError(:final error) => ErrorView(error: error, onRetry: onRetry),
    _ => const LoadingView(),
  };
}

void showErrorSnack(BuildContext context, Object error) {
  final message = describeError(context.l10n, error).message;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

void showInfoSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

Future<bool> confirmDialog(BuildContext context, {required String message, String? confirmLabel, bool destructive = false}) async {
  final l = context.l10n;
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.commonCancel)),
        FilledButton(
          style: destructive
              ? FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error, minimumSize: const Size(64, 40))
              : FilledButton.styleFrom(minimumSize: const Size(64, 40)),
          onPressed: () => Navigator.pop(context, true),
          child: Text(confirmLabel ?? l.commonConfirm),
        ),
      ],
    ),
  );
  return result ?? false;
}
