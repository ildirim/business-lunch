import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/application/session_controller.dart';
import '../../discovery/application/discovery_providers.dart';
import '../../discovery/data/discovery_models.dart';
import '../../subscriptions/application/subscription_providers.dart';
import '../../subscriptions/data/subscription_models.dart';
import '../../subscriptions/presentation/plan_widgets.dart';
import '../../subscriptions/presentation/plans_screen.dart';
import '../application/home_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _refresh(WidgetRef ref) {
    ref.invalidate(currentLocationProvider);
    ref.invalidate(nearbyRestaurantsProvider);
    ref.invalidate(recommendedRestaurantsProvider);
    ref.invalidate(recentRestaurantsProvider);
    return ref.refresh(mySubscriptionsProvider.future);
  }

  void _getLunch(BuildContext context, WidgetRef ref) {
    ref.read(discoveryFiltersProvider.notifier).readyForLunch();
    context.go('/discover');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final user = ref.watch(sessionControllerProvider).user;
    final mine = ref.watch(mySubscriptionsProvider);
    final active = mine.value?.active;
    final todayLeft = active?.usage?.remaining.today;
    final lunchUsedToday = todayLeft != null && todayLeft <= 0;
    final firstName = (user?.fullName ?? '').split(' ').first;
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              title: Text(l.homeGreeting(firstName), style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: switch (mine) {
                  AsyncData(:final value) => _SubscriptionBlock(value: value),
                  AsyncError(:final error) => Card(
                    child: ErrorView(error: error, compact: true, onRetry: () => ref.invalidate(mySubscriptionsProvider)),
                  ),
                  _ => const SizedBox(height: 160, child: LoadingView()),
                },
              ),
            ),
            if (active != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _TodayAvailability(lunchUsedToday: lunchUsedToday),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        key: const Key('home.getLunch'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(60),
                          backgroundColor: AppColors.accent,
                          foregroundColor: Colors.black87,
                        ),
                        onPressed: lunchUsedToday ? null : () => _getLunch(context, ref),
                        icon: const Icon(Icons.qr_code_2_rounded, size: 28),
                        label: Text(l.homeGetLunch, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ),
              ),
            if (active != null) ...[
              SliverToBoxAdapter(
                child: SectionHeader(title: l.homeRecommended, subtitle: l.homeRecommendedHint),
              ),
              SliverToBoxAdapter(
                child: _RestaurantStrip(
                  value: ref.watch(recommendedRestaurantsProvider).whenData((r) => r.page.items),
                  onRetry: () => ref.invalidate(recommendedRestaurantsProvider),
                ),
              ),
            ],
            SliverToBoxAdapter(
              child: SectionHeader(
                title: l.homeNearby,
                trailing: TextButton(onPressed: () => context.go('/discover'), child: Text(l.commonSeeAll)),
              ),
            ),
            SliverToBoxAdapter(
              child: ref.watch(currentLocationProvider).value == null && !ref.watch(currentLocationProvider).isLoading
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Card(
                        child: ListTile(
                          leading: const Icon(Icons.location_off_outlined),
                          title: Text(l.homeLocationOff),
                          trailing: TextButton(onPressed: () => ref.invalidate(currentLocationProvider), child: Text(l.commonRetry)),
                        ),
                      ),
                    )
                  : _RestaurantStrip(value: ref.watch(nearbyRestaurantsProvider), onRetry: () => ref.invalidate(nearbyRestaurantsProvider)),
            ),
            SliverToBoxAdapter(child: SectionHeader(title: l.homeRecent)),
            SliverToBoxAdapter(child: _RecentStrip(onRetry: () => ref.invalidate(recentRestaurantsProvider))),
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }
}

class _SubscriptionBlock extends StatelessWidget {
  const _SubscriptionBlock({required this.value});
  final MySubscriptions value;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (value.active != null) {
      return SubscriptionSummaryCard(key: const Key('home.subscription'), subscription: value.active!, onTap: () => context.go('/plans'));
    }
    return Column(
      children: [
        Card(
          key: const Key('home.noSubscription'),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.homeNoSubscriptionTitle, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(l.homeNoSubscriptionBody),
                const SizedBox(height: 16),
                FilledButton(onPressed: () => context.go('/plans'), child: Text(l.homeChoosePlan)),
              ],
            ),
          ),
        ),
        if (value.pending != null) ...[const SizedBox(height: 12), PendingPurchaseCard(subscription: value.pending!)],
      ],
    );
  }
}

class _TodayAvailability extends ConsumerWidget {
  const _TodayAvailability({required this.lunchUsedToday});
  final bool lunchUsedToday;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final recommended = ref.watch(recommendedRestaurantsProvider);
    final count = recommended.value?.page.total;
    final text = lunchUsedToday ? l.homeNoLunchToday : (count == null ? '…' : l.homeServingNow(count));
    final ok = !lunchUsedToday && (count ?? 0) > 0;
    return Card(
      child: ListTile(
        leading: Icon(ok ? Icons.restaurant_rounded : Icons.no_meals_outlined, color: ok ? AppColors.success : AppColors.muted),
        title: Text(l.homeTodayAvailability, style: Theme.of(context).textTheme.labelLarge),
        subtitle: Text(text, key: const Key('home.today')),
      ),
    );
  }
}

class _RestaurantStrip extends StatelessWidget {
  const _RestaurantStrip({required this.value, required this.onRetry});
  final AsyncValue<List<RestaurantSummary>> value;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return switch (value) {
      AsyncData(:final value) when value.isEmpty => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Text(l.discoverEmpty, style: Theme.of(context).textTheme.bodyMedium),
      ),
      AsyncData(:final value) => SizedBox(
        height: 150,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: value.length,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (context, i) => _RestaurantTile(restaurant: value[i]),
        ),
      ),
      AsyncError(:final error) => ErrorView(error: error, compact: true, onRetry: onRetry),
      _ => const SizedBox(height: 150, child: LoadingView()),
    };
  }
}

class _RestaurantTile extends StatelessWidget {
  const _RestaurantTile({required this.restaurant});
  final RestaurantSummary restaurant;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return SizedBox(
      width: 220,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/restaurants/${restaurant.id}'),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    RestaurantLogo(name: restaurant.name, url: restaurant.logoUrl, size: 40),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        restaurant.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                if (restaurant.nearestBranch != null)
                  Text(restaurant.nearestBranch!.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall),
                Text(
                  [if (restaurant.distanceMeters != null) l.distance(restaurant.distanceMeters!), l.eligibleMenus(restaurant.eligibleMenuCount)].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.primary),
                ),
                const SizedBox(height: 4),
                StatusPill(
                  label: restaurant.servingLunchNow ? l.servingNow : l.notServingNow,
                  color: restaurant.servingLunchNow ? AppColors.success : AppColors.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RecentStrip extends ConsumerWidget {
  const _RecentStrip({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return switch (ref.watch(recentRestaurantsProvider)) {
      AsyncData(:final value) when value.isEmpty => Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Text(l.historyEmpty)),
      AsyncData(:final value) => SizedBox(
        height: 96,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: value.length,
          separatorBuilder: (_, _) => const SizedBox(width: 16),
          itemBuilder: (context, i) => InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => context.push('/restaurants/${value[i].id}'),
            child: SizedBox(
              width: 72,
              child: Column(
                children: [
                  RestaurantLogo(name: value[i].name, url: value[i].logoUrl, size: 56),
                  const SizedBox(height: 6),
                  Text(value[i].name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.labelSmall),
                ],
              ),
            ),
          ),
        ),
      ),
      AsyncError(:final error) => ErrorView(error: error, compact: true, onRetry: onRetry),
      _ => const SizedBox(height: 96, child: LoadingView()),
    };
  }
}
