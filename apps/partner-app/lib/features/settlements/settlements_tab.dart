import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/money.dart';
import '../../core/session.dart';
import '../../core/widgets.dart';

typedef Settlement = ({String period, int lunches, String total, bool isPaid});

final settlementsProvider = FutureProvider.autoDispose<List<Settlement>>((ref) async {
  ref.watch(accountIdProvider);
  final rows = await ref
      .watch(apiClientProvider)
      .get<List<dynamic>>('/partner/settlements', query: {'pageSize': 50});
  // Periods are calendar days sent as midnight UTC, so they must not move to local time.
  String day(Object? iso) => (iso! as String).substring(0, 10);
  return [
    for (final row in rows.cast<Json>())
      (
        period: '${day(row['periodStart'])} to ${day(row['periodEnd'])}',
        lunches: row['redemptionCount'] as int,
        total: formatMoney(row['totalMinor'] as int, row['currency'] as String),
        isPaid: row['status'] == 'PAID',
      ),
  ];
});

/// Payouts from the platform. Only managers see this tab.
class SettlementsTab extends ConsumerWidget {
  const SettlementsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncList<Settlement>(
    value: ref.watch(settlementsProvider),
    onRefresh: () async => ref.invalidate(settlementsProvider),
    emptyText: 'Payouts will appear here after the first settlement.',
    itemBuilder: (context, settlement) => ListTile(
      title: Text(settlement.period),
      subtitle: Text('${settlement.lunches} lunches, ${settlement.isPaid ? 'paid' : 'pending'}'),
      trailing: Text(settlement.total),
    ),
  );
}
