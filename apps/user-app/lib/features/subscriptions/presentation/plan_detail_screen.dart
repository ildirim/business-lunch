import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/state_views.dart';
import '../application/subscription_providers.dart';
import '../data/subscription_models.dart';
import 'plan_widgets.dart';

/// Plan details: price, duration, limits and exactly which restaurants, branches and menus it covers.
class PlanDetailScreen extends ConsumerWidget {
  const PlanDetailScreen({super.key, required this.planId});
  final String planId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final plan = ref.watch(planDetailProvider(planId));
    final active = ref.watch(mySubscriptionsProvider).value?.active;
    return Scaffold(
      appBar: AppBar(title: Text(plan.value?.name ?? '')),
      body: AsyncBody(
        value: plan,
        onRetry: () => ref.invalidate(planDetailProvider(planId)),
        builder: (p) => _PlanBody(plan: p),
      ),
      bottomNavigationBar: plan.hasValue
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: active != null
                    ? Text(active.planId == planId ? l.plansCurrent : l.errorSubscriptionActive, textAlign: TextAlign.center)
                    : FilledButton(key: const Key('plan.buy'), onPressed: () => context.push('/plans/$planId/checkout'), child: Text(l.plansBuy)),
              ),
            )
          : null,
    );
  }
}

class _PlanBody extends StatelessWidget {
  const _PlanBody({required this.plan});
  final Plan plan;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final grouped = groupPlanMenus(plan.menus);
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Fmt.money(plan.price, plan.currency),
                style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800, color: theme.colorScheme.primary),
              ),
              Text(l.plansDuration(plan.durationMonths), style: theme.textTheme.titleMedium),
              if (plan.description != null && plan.description!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(plan.description!, style: theme.textTheme.bodyLarge),
              ],
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      InfoRow(label: l.plansPrice, value: Fmt.money(plan.price, plan.currency)),
                      InfoRow(label: l.plansDurationLabel, value: l.plansDuration(plan.durationMonths)),
                      InfoRow(label: l.plansLimitDaily, value: l.limit(plan.dailyLunchLimit)),
                      InfoRow(label: l.plansLimitMonthly, value: l.limit(plan.monthlyLunchLimit)),
                      InfoRow(label: l.plansLimitTotal, value: l.limit(plan.totalLunchLimit)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        SectionHeader(title: l.plansIncludedMenus, subtitle: l.plansMenuCount(plan.menus.length)),
        for (final MapEntry(key: restaurant, value: branches) in grouped.entries)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        RestaurantLogo(name: restaurant.name, url: restaurant.logoUrl, size: 40),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(restaurant.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                    for (final MapEntry(key: branch, value: menus) in branches.entries) ...[
                      const SizedBox(height: 10),
                      Text('${branch.name} · ${branch.city}', style: theme.textTheme.titleSmall),
                      for (final m in menus)
                        Padding(
                          padding: const EdgeInsets.only(left: 8, top: 4),
                          child: Row(
                            children: [
                              const Icon(Icons.check, size: 16),
                              const SizedBox(width: 6),
                              Expanded(child: Text(m.name)),
                              Text(Fmt.money(m.regularPrice, m.currency), style: theme.textTheme.bodySmall),
                            ],
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
