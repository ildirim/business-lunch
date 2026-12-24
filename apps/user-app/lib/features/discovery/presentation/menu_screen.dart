import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/state_views.dart';
import '../../subscriptions/presentation/plan_widgets.dart';
import '../application/discovery_providers.dart';
import '../data/discovery_models.dart';
import 'discovery_widgets.dart';

/// Menu details. Redeemable menus lead to the QR code; others explain why and, when the plan
/// does not include the menu, list the plans that do.
class MenuScreen extends ConsumerWidget {
  const MenuScreen({super.key, required this.menuId, this.branchId});
  final String menuId;
  final String? branchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final menu = ref.watch(menuDetailProvider(menuId));
    final m = menu.value;
    return Scaffold(
      appBar: AppBar(title: Text(m?.name ?? '')),
      body: AsyncBody(
        value: menu,
        onRetry: () => ref.invalidate(menuDetailProvider(menuId)),
        builder: (m) => RefreshIndicator(
          onRefresh: () => ref.refresh(menuDetailProvider(menuId).future),
          child: _MenuBody(menu: m),
        ),
      ),
      bottomNavigationBar: m != null && m.isRedeemable
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: FilledButton.icon(
                  key: const Key('menu.getQr'),
                  onPressed: () => context.push('/qr?branchId=${branchId ?? m.branchId}&menuId=${m.id}'),
                  icon: const Icon(Icons.qr_code_2_rounded),
                  label: Text(l.menuGetQr),
                ),
              ),
            )
          : null,
    );
  }
}

class _MenuBody extends ConsumerWidget {
  const _MenuBody({required this.menu});
  final MenuView menu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final needsPlan = menu.access == MenuAccess.upgradeRequired || menu.access == MenuAccess.subscriptionRequired;
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        MenuImage(url: menu.imageUrl, height: 200),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MenuAccessBadge(access: menu.access),
              const SizedBox(height: 10),
              Text(menu.name, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
              if (menu.restaurant != null || menu.branch != null)
                Text(
                  [menu.restaurant?.name, menu.branch?.name].whereType<String>().join(' · '),
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              if (menu.description != null && menu.description!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(menu.description!, style: theme.textTheme.bodyLarge),
              ],
              const SizedBox(height: 12),
              InfoRow(label: l.menuRegularPrice, value: Fmt.money(menu.regularPrice, menu.currency), emphasize: true),
              InfoRow(label: l.branchOpeningHours, value: l.menuServedOn(l.weekdays(menu.availableDays), menu.startTime, menu.endTime)),
              if (menu.access == MenuAccess.unavailable)
                for (final reason in menu.availability.reasons)
                  ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.info_outline), title: Text(l.availabilityReason(reason))),
            ],
          ),
        ),
        if (menu.items.isNotEmpty) ...[
          SectionHeader(title: l.menuItems),
          for (final item in [...menu.items]..sort((a, b) => a.displayOrder.compareTo(b.displayOrder)))
            ListTile(
              leading: item.imageUrl == null
                  ? const Icon(Icons.restaurant)
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(item.imageUrl!, width: 48, height: 48, fit: BoxFit.cover, errorBuilder: (_, _, _) => const Icon(Icons.restaurant)),
                    ),
              title: Text(item.name),
              subtitle: item.description == null ? null : Text(item.description!),
            ),
        ],
        if (needsPlan) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Card(
              color: theme.colorScheme.tertiaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  menu.access == MenuAccess.upgradeRequired ? l.menuNotIncludedExplanation(menu.eligibility.planName ?? '') : l.menuNoSubscriptionExplanation,
                  style: TextStyle(color: theme.colorScheme.onTertiaryContainer),
                ),
              ),
            ),
          ),
          SectionHeader(title: l.menuUpgradeOptions),
          _UpgradeOptions(menuId: menu.id),
        ],
      ],
    );
  }
}

class _UpgradeOptions extends ConsumerWidget {
  const _UpgradeOptions({required this.menuId});
  final String menuId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return switch (ref.watch(upgradePlansProvider(menuId))) {
      AsyncData(:final value) when value.isEmpty => Padding(padding: const EdgeInsets.all(20), child: Text(l.menuNoUpgradeOptions)),
      AsyncData(:final value) => Column(
        children: [
          for (final plan in value)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: PlanCard(plan: plan, onTap: () => context.push('/plans/${plan.id}')),
            ),
        ],
      ),
      AsyncError(:final error) => ErrorView(error: error, compact: true, onRetry: () => ref.invalidate(upgradePlansProvider(menuId))),
      _ => const Padding(padding: EdgeInsets.all(24), child: LoadingView()),
    };
  }
}
