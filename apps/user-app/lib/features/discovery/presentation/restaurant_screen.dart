import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/state_views.dart';
import '../application/discovery_providers.dart';
import '../data/discovery_models.dart';

class RestaurantScreen extends ConsumerWidget {
  const RestaurantScreen({super.key, required this.restaurantId});
  final String restaurantId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(restaurantDetailProvider(restaurantId));
    return Scaffold(
      appBar: AppBar(title: Text(detail.value?.name ?? '')),
      body: AsyncBody(
        value: detail,
        onRetry: () => ref.invalidate(restaurantDetailProvider(restaurantId)),
        builder: (r) => RefreshIndicator(
          onRefresh: () => ref.refresh(restaurantDetailProvider(restaurantId).future),
          child: _RestaurantBody(restaurant: r),
        ),
      ),
    );
  }
}

class _RestaurantBody extends StatelessWidget {
  const _RestaurantBody({required this.restaurant});
  final RestaurantDetail restaurant;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final branches = [...restaurant.branches]..sort((a, b) => (a.distanceMeters ?? 1 << 30).compareTo(b.distanceMeters ?? 1 << 30));
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              RestaurantLogo(name: restaurant.name, url: restaurant.logoUrl, size: 72),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(restaurant.name, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                    Text(l.branchesCount(branches.length), style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (restaurant.description != null && restaurant.description!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(restaurant.description!, style: theme.textTheme.bodyLarge),
          ),
        SectionHeader(title: l.restaurantBranches),
        for (final b in branches)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                title: Text(b.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(b.addressLine),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (b.distanceMeters != null) StatusPill(label: l.distance(b.distanceMeters!), color: AppColors.brand, icon: Icons.near_me),
                        StatusPill(
                          label: b.isLunchAvailable ? l.lunchHours(b.lunchStartTime, b.lunchEndTime) : l.branchNoLunch,
                          color: b.isLunchAvailable ? AppColors.success : AppColors.muted,
                          icon: Icons.schedule,
                        ),
                      ],
                    ),
                  ],
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/branches/${b.id}'),
              ),
            ),
          ),
      ],
    );
  }
}
