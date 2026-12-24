import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../data/subscription_models.dart';

class PlanCard extends StatelessWidget {
  const PlanCard({super.key, required this.plan, required this.onTap, this.current = false, this.trailing});
  final Plan plan;
  final VoidCallback onTap;
  final bool current;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(plan.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                        ),
                        if (current) ...[const SizedBox(width: 8), StatusPill(label: l.plansCurrent, color: AppColors.success)],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${Fmt.money(plan.price, plan.currency)} · ${l.plansDuration(plan.durationMonths)}',
                      style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary),
                    ),
                    if (plan.description != null && plan.description!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(plan.description!, maxLines: 2, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        StatusPill(label: '${l.plansLimitDaily}: ${l.limit(plan.dailyLunchLimit)}', color: AppColors.brand),
                        StatusPill(label: '${l.plansLimitMonthly}: ${l.limit(plan.monthlyLunchLimit)}', color: AppColors.brand),
                        if (plan.totalLunchLimit != null) StatusPill(label: '${l.plansLimitTotal}: ${plan.totalLunchLimit}', color: AppColors.brand),
                        if (plan.menuCount != null) StatusPill(label: l.plansMenuCount(plan.menuCount!), color: AppColors.muted, icon: Icons.restaurant_menu),
                      ],
                    ),
                  ],
                ),
              ),
              trailing ?? const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

/// Plan menus grouped restaurant → branch → menus.
Map<PlanMenuRestaurant, Map<PlanMenuBranch, List<PlanMenu>>> groupPlanMenus(List<PlanMenu> menus) {
  final result = <String, (PlanMenuRestaurant, Map<String, (PlanMenuBranch, List<PlanMenu>)>)>{};
  for (final m in menus) {
    final r = result.putIfAbsent(m.branch.restaurant.id, () => (m.branch.restaurant, {}));
    r.$2.putIfAbsent(m.branch.id, () => (m.branch, [])).$2.add(m);
  }
  final sorted = result.values.toList()..sort((a, b) => a.$1.name.compareTo(b.$1.name));
  return {
    for (final (restaurant, branches) in sorted) restaurant: {for (final (branch, list) in branches.values) branch: list},
  };
}

/// Active subscription summary with remaining lunches.
class SubscriptionSummaryCard extends StatelessWidget {
  const SubscriptionSummaryCard({super.key, required this.subscription, this.onTap});
  final Subscription subscription;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final remaining = subscription.usage?.remaining;
    final onPrimary = scheme.onPrimary;
    return Card(
      color: scheme.primary,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      subscription.planName,
                      style: theme.textTheme.titleLarge?.copyWith(color: onPrimary, fontWeight: FontWeight.w700),
                    ),
                  ),
                  StatusPill(label: l.subscriptionStatus(subscription.status), color: onPrimary),
                ],
              ),
              if (subscription.endsAt != null)
                Text(l.homeValidUntil(Fmt.date(subscription.endsAt!)), style: theme.textTheme.bodyMedium?.copyWith(color: onPrimary.withValues(alpha: 0.85))),
              const SizedBox(height: 16),
              Text(l.homeLunchesLeft, style: theme.textTheme.labelMedium?.copyWith(color: onPrimary.withValues(alpha: 0.85))),
              const SizedBox(height: 6),
              Row(
                children: [
                  _Remaining(label: l.homeRemainingToday, value: l.limit(remaining?.today), color: onPrimary),
                  _Remaining(label: l.homeRemainingMonth, value: l.limit(remaining?.thisMonth), color: onPrimary),
                  _Remaining(label: l.homeRemainingTotal, value: l.limit(remaining?.total), color: onPrimary),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Remaining extends StatelessWidget {
  const _Remaining({required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Semantics(
      label: '$label: $value',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: color, fontWeight: FontWeight.w800),
          ),
          Text(label, style: TextStyle(color: color.withValues(alpha: 0.85), fontSize: 12)),
        ],
      ),
    ),
  );
}
