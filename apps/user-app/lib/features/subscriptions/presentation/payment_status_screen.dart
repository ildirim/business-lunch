import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/state_views.dart';
import '../application/subscription_providers.dart';

/// Payment status as reported by the API: pending, succeeded, failed or cancelled. The screen
/// polls the server; nothing here can mark a payment as paid.
class PaymentStatusScreen extends ConsumerWidget {
  const PaymentStatusScreen({super.key, required this.paymentId});
  final String paymentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final provider = paymentStatusProvider(paymentId);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final payment = state.payment;
    final sandbox = ref.watch(appConfigProvider).sandboxPayments;
    final theme = Theme.of(context);

    if (state.view == PaymentView.loading) {
      return Scaffold(
        appBar: AppBar(title: Text(l.paymentTitle)),
        body: const LoadingView(),
      );
    }
    if (state.view == PaymentView.error) {
      return Scaffold(
        appBar: AppBar(title: Text(l.paymentTitle)),
        body: ErrorView(error: state.error!, onRetry: controller.refresh),
      );
    }

    final (icon, color, title, body) = switch (state.view) {
      PaymentView.succeeded => (
        Icons.check_circle_rounded,
        AppColors.success,
        l.paymentSucceeded,
        state.subscriptionActive ? l.paymentSucceededBody : l.paymentAwaitingProvider,
      ),
      PaymentView.failed => (Icons.cancel_rounded, AppColors.danger, l.paymentFailed, l.paymentFailedBody),
      PaymentView.cancelled => (Icons.block_rounded, AppColors.muted, l.paymentCancelled, l.paymentFailedBody),
      _ => (Icons.hourglass_top_rounded, AppColors.warning, l.paymentPending, payment?.checkoutUrl == null ? l.paymentAwaitingProvider : l.paymentPendingBody),
    };
    final pending = state.view == PaymentView.pending;

    return Scaffold(
      appBar: AppBar(
        title: Text(l.paymentTitle),
        actions: [IconButton(tooltip: l.commonRefresh, onPressed: controller.refresh, icon: const Icon(Icons.refresh))],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 24),
            Icon(icon, size: 88, color: color),
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              child: Text(
                title,
                key: const Key('payment.title'),
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 8),
            Text(body, textAlign: TextAlign.center, style: theme.textTheme.bodyLarge),
            if (payment != null) ...[
              const SizedBox(height: 16),
              Text(Fmt.money(payment.amount, payment.currency), textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
            ],
            if (pending) ...[
              const SizedBox(height: 24),
              const Center(child: SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 2.5))),
            ],
            if (state.error != null) ErrorView(error: state.error!, compact: true),
            if (state.checkoutFailed)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  l.paymentCheckoutFailed,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            const SizedBox(height: 32),
            if (pending && payment?.checkoutUrl != null) ...[
              FilledButton.icon(onPressed: controller.openCheckout, icon: const Icon(Icons.open_in_new), label: Text(l.paymentOpenCheckout)),
              const SizedBox(height: 12),
            ],
            if (pending && sandbox) ...[
              Text(l.paymentSandbox, textAlign: TextAlign.center, style: theme.textTheme.labelMedium),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('payment.sandboxDecline'),
                      onPressed: state.busy ? null : () => controller.sandboxComplete(succeed: false),
                      child: Text(l.paymentSandboxDecline),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.tonal(
                      key: const Key('payment.sandboxApprove'),
                      onPressed: state.busy ? null : () => controller.sandboxComplete(succeed: true),
                      child: Text(l.paymentSandboxApprove),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            if (pending)
              TextButton(
                key: const Key('payment.cancel'),
                onPressed: state.busy
                    ? null
                    : () async {
                        if (await confirmDialog(context, message: l.paymentCancelConfirm, destructive: true)) await controller.cancelPurchase();
                      },
                child: Text(l.paymentCancel),
              ),
            if (state.view == PaymentView.succeeded) FilledButton(onPressed: () => context.go('/home'), child: Text(l.paymentToHome)),
            if (state.view == PaymentView.failed || state.view == PaymentView.cancelled)
              FilledButton(onPressed: () => context.go('/plans'), child: Text(l.paymentTryAgain)),
          ],
        ),
      ),
    );
  }
}
