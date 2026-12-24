import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/state_views.dart';
import '../application/subscription_providers.dart';
import '../data/subscription_models.dart';
import 'plan_widgets.dart';

/// Subscription tab: the user's subscription (active, pending payment or expired) and the plans
/// on sale, with multi-select comparison.
class PlansScreen extends ConsumerStatefulWidget {
  const PlansScreen({super.key});

  @override
  ConsumerState<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends ConsumerState<PlansScreen> {
  final Set<String> _compare = {};

  Future<void> _refresh() {
    ref.invalidate(mySubscriptionsProvider);
    ref.invalidate(lastEndedSubscriptionProvider);
    return ref.refresh(plansProvider.future);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final mine = ref.watch(mySubscriptionsProvider);
    final plans = ref.watch(plansProvider);
    final activePlanId = mine.value?.active?.planId;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.plansTitle),
        actions: [IconButton(tooltip: l.subscriptionHistory, icon: const Icon(Icons.history), onPressed: () => context.push('/plans/history'))],
      ),
      floatingActionButton: _compare.length >= 2
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/plans/compare?ids=${_compare.join(',')}'),
              icon: const Icon(Icons.compare_arrows),
              label: Text('${l.plansCompare} (${_compare.length})'),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            SectionHeader(title: l.plansMySubscription),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _MySubscription(value: mine),
            ),
            SectionHeader(title: l.plansAvailable, subtitle: l.plansCompareHint),
            switch (plans) {
              AsyncData(:final value) when value.isEmpty => EmptyView(title: l.plansEmpty, icon: Icons.card_membership),
              AsyncData(:final value) => Column(
                children: [
                  for (final plan in value)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: PlanCard(
                        key: Key('plan.${plan.id}'),
                        plan: plan,
                        current: plan.id == activePlanId,
                        onTap: () => context.push('/plans/${plan.id}'),
                        trailing: Checkbox(
                          semanticLabel: '${l.plansCompare}: ${plan.name}',
                          value: _compare.contains(plan.id),
                          onChanged: (v) => setState(() => v == true ? _compare.add(plan.id) : _compare.remove(plan.id)),
                        ),
                      ),
                    ),
                ],
              ),
              AsyncError(:final error) => ErrorView(error: error, compact: true, onRetry: () => ref.invalidate(plansProvider)),
              _ => const Padding(padding: EdgeInsets.all(32), child: LoadingView()),
            },
          ],
        ),
      ),
    );
  }
}

class _MySubscription extends ConsumerWidget {
  const _MySubscription({required this.value});
  final AsyncValue<MySubscriptions> value;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return switch (value) {
      AsyncData(:final value) => Column(
        children: [
          if (value.active != null) SubscriptionSummaryCard(subscription: value.active!),
          if (value.pending != null) ...[if (value.active != null) const SizedBox(height: 12), PendingPurchaseCard(subscription: value.pending!)],
          if (value.active == null && value.pending == null) const _NoSubscription(),
        ],
      ),
      AsyncError(:final error) => ErrorView(error: error, compact: true, onRetry: () => ref.invalidate(mySubscriptionsProvider)),
      _ => Padding(
        padding: const EdgeInsets.all(24),
        child: LoadingView(message: l.plansMySubscription),
      ),
    };
  }
}

class _NoSubscription extends ConsumerWidget {
  const _NoSubscription();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final ended = ref.watch(lastEndedSubscriptionProvider).value;
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Icon(ended != null ? Icons.event_busy : Icons.card_membership, color: ended != null ? AppColors.warning : null),
        title: Text(ended != null ? l.subscriptionStatusEXPIRED : l.homeNoSubscriptionTitle, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(ended != null ? l.subscriptionExpiredNotice(ended.planName) : l.homeNoSubscriptionBody),
      ),
    );
  }
}

/// A purchase waiting for the provider's confirmation; leads to the payment status screen.
class PendingPurchaseCard extends StatelessWidget {
  const PendingPurchaseCard({super.key, required this.subscription});
  final Subscription subscription;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final payment = subscription.payments.where((p) => p.isPending).firstOrNull ?? subscription.payments.firstOrNull;
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: const Icon(Icons.hourglass_top_rounded, color: AppColors.warning),
        title: Text('${subscription.planName} · ${l.homePendingPayment}', style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(Fmt.money(subscription.userContribution, subscription.currency)),
        trailing: const Icon(Icons.chevron_right),
        onTap: payment == null ? null : () => context.push('/payments/${payment.id}'),
      ),
    );
  }
}
