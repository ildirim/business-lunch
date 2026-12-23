import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/map_launcher.dart';
import '../../core/widgets.dart';
import 'lunch_data.dart';

/// The subscription and the menus it includes.
class LunchTab extends ConsumerWidget {
  const LunchTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscription = ref.watch(subscriptionProvider).value;
    return AsyncList<LunchMenu>(
      value: ref.watch(menusProvider),
      onRefresh: () async {
        ref.invalidate(subscriptionProvider);
        ref.invalidate(menusProvider);
      },
      emptyText: subscription == null
          ? 'You have no active subscription yet. See Plans for what is available.'
          : 'Your plan has no menus at the moment.',
      header: subscription == null ? null : _SubscriptionCard(subscription),
      itemBuilder: (context, menu) => _MenuCard(menu),
    );
  }
}

class _SubscriptionCard extends StatelessWidget {
  const _SubscriptionCard(this.subscription);

  final Subscription subscription;

  @override
  Widget build(BuildContext context) {
    final total = subscription.leftTotal;
    return Card.filled(
      child: ListTile(
        title: Text(subscription.planName),
        subtitle: Text(
          'Until ${formatDateTime(subscription.endsAt)}'
          '${total == null ? '' : '\n$total lunches left in total'}',
        ),
        trailing: Text(
          subscription.leftToday > 0 ? '${subscription.leftToday} left today' : 'Used today',
        ),
      ),
    );
  }
}

class _MenuCard extends ConsumerWidget {
  const _MenuCard(this.menu);

  final LunchMenu menu;

  Future<void> _showMap(BuildContext context, WidgetRef ref) async {
    final opened = await ref
        .read(mapLauncherProvider)
        .show(latitude: menu.latitude, longitude: menu.longitude);
    if (opened || !context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('No map app could be opened')));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(menu.name, style: Theme.of(context).textTheme.titleMedium),
          if (menu.items.isNotEmpty) Text(menu.items.join(', ')),
          const SizedBox(height: 8),
          Text('${menu.restaurant}, ${menu.branch}'),
          Text(menu.address),
          Text('Served ${menu.hours}'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              FilledButton(
                onPressed: () => context.push('/qr/${menu.id}'),
                child: const Text('Get lunch'),
              ),
              OutlinedButton(onPressed: () => _showMap(context, ref), child: const Text('Map')),
            ],
          ),
        ],
      ),
    ),
  );
}
