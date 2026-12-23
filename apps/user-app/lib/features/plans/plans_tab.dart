import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/money.dart';
import '../../core/session.dart';
import '../../core/widgets.dart';

typedef Plan = ({String name, String? description, String price, int months, int menus});

final plansProvider = FutureProvider.autoDispose<List<Plan>>((ref) async {
  ref.watch(accountIdProvider);
  final rows = await ref.watch(apiClientProvider).get<List<dynamic>>('/user/plans');
  return [
    for (final row in rows.cast<Json>())
      (
        name: row['name'] as String,
        description: row['description'] as String?,
        price: formatMoney(row['priceMinor'] as int, row['currency'] as String),
        months: row['durationMonths'] as int,
        menus: (row['_count'] as Json)['menus'] as int,
      ),
  ];
});

class PlansTab extends ConsumerWidget {
  const PlansTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncList<Plan>(
    value: ref.watch(plansProvider),
    onRefresh: () async => ref.invalidate(plansProvider),
    emptyText: 'No plans are on sale at the moment.',
    header: const Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Text('To subscribe, contact Business Lunch. They activate your plan after payment.'),
    ),
    itemBuilder: (context, plan) => Card(
      child: ListTile(
        title: Text(plan.name),
        subtitle: Text(
          [
            ?plan.description,
            '${plan.months} ${plan.months == 1 ? 'month' : 'months'}, ${plan.menus} menus',
          ].join('\n'),
        ),
        trailing: Text(plan.price),
      ),
    ),
  );
}
