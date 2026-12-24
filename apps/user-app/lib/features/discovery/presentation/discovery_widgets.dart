import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../data/discovery_models.dart';

/// Restaurant row: logo, name, nearest branch, address, distance, lunch status, menus in plan.
class RestaurantCard extends StatelessWidget {
  const RestaurantCard({super.key, required this.restaurant, required this.onTap, this.compact = false});
  final RestaurantSummary restaurant;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final branch = restaurant.nearestBranch;
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RestaurantLogo(name: restaurant.name, url: restaurant.logoUrl),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            restaurant.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        if (restaurant.distanceMeters != null)
                          Text(l.distance(restaurant.distanceMeters!), style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary)),
                      ],
                    ),
                    if (branch != null) ...[
                      const SizedBox(height: 2),
                      Text(branch.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyMedium),
                      Text(branch.addressLine, maxLines: compact ? 1 : 2, overflow: TextOverflow.ellipsis, style: muted),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        StatusPill(
                          label: restaurant.servingLunchNow ? l.servingNow : l.notServingNow,
                          color: restaurant.servingLunchNow ? AppColors.success : AppColors.muted,
                          icon: restaurant.servingLunchNow ? Icons.schedule : Icons.schedule_outlined,
                        ),
                        StatusPill(
                          label: l.eligibleMenus(restaurant.eligibleMenuCount),
                          color: restaurant.eligibleMenuCount > 0 ? AppColors.brand : AppColors.warning,
                          icon: Icons.restaurant_menu,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Included in current plan" / "Upgrade required" / "Currently unavailable".
class MenuAccessBadge extends StatelessWidget {
  const MenuAccessBadge({super.key, required this.access});
  final MenuAccess access;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return switch (access) {
      MenuAccess.included => StatusPill(label: l.menuIncluded, color: AppColors.success, icon: Icons.check_circle),
      MenuAccess.unavailable => StatusPill(label: l.menuUnavailable, color: AppColors.muted, icon: Icons.block),
      MenuAccess.upgradeRequired => StatusPill(label: l.menuUpgradeRequired, color: AppColors.warning, icon: Icons.upgrade),
      MenuAccess.subscriptionRequired => StatusPill(label: l.menuSubscriptionRequired, color: AppColors.warning, icon: Icons.card_membership),
    };
  }
}

class MenuCard extends StatelessWidget {
  const MenuCard({super.key, required this.menu, required this.onTap, this.selected = false, this.onSelect});
  final MenuView menu;
  final VoidCallback onTap;
  final bool selected;

  /// Present only for menus that can be redeemed now.
  final VoidCallback? onSelect;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dimmed = !menu.isRedeemable;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: selected ? scheme.primary : scheme.outlineVariant.withValues(alpha: 0.5), width: selected ? 2 : 1),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Opacity(
              opacity: dimmed ? 0.55 : 1,
              child: MenuImage(url: menu.imageUrl, height: 120),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MenuAccessBadge(access: menu.access),
                        const SizedBox(height: 8),
                        Text(menu.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                        if (menu.description != null && menu.description!.isNotEmpty)
                          Text(
                            menu.description!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        if (menu.items.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(menu.items.map((i) => i.name).join(' · '), maxLines: 2, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall),
                        ],
                        const SizedBox(height: 6),
                        Text('${l.menuRegularPrice}: ${Fmt.money(menu.regularPrice, menu.currency)}', style: theme.textTheme.labelLarge),
                        if (menu.access == MenuAccess.unavailable && menu.availability.reasons.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              l.availabilityReason(menu.availability.reasons.first),
                              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (onSelect != null)
                    IconButton(
                      tooltip: menu.name,
                      isSelected: selected,
                      onPressed: onSelect,
                      icon: const Icon(Icons.radio_button_unchecked),
                      selectedIcon: Icon(Icons.radio_button_checked, color: scheme.primary),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
