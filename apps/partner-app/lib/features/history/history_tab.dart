import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/session.dart';
import '../../core/widgets.dart';

typedef Redemption = ({String guest, String menu, String branch, DateTime time});

final historyProvider = FutureProvider.autoDispose<List<Redemption>>((ref) async {
  ref.watch(accountIdProvider);
  final rows = await ref
      .watch(apiClientProvider)
      .get<List<dynamic>>('/partner/redemptions', query: {'pageSize': 100});
  return [
    for (final row in rows.cast<Json>())
      (
        guest: (row['user'] as Json)['fullName'] as String,
        menu: (row['menu'] as Json)['name'] as String,
        branch: (row['branch'] as Json)['name'] as String,
        time: DateTime.parse(row['redeemedAt'] as String),
      ),
  ];
});

/// The latest 100 lunches of the branch, or of all branches for a manager.
class HistoryTab extends ConsumerWidget {
  const HistoryTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncList<Redemption>(
    value: ref.watch(historyProvider),
    onRefresh: () async => ref.invalidate(historyProvider),
    emptyText: 'Redeemed lunches will appear here.',
    itemBuilder: (context, lunch) => ListTile(
      title: Text(lunch.menu),
      subtitle: Text('${lunch.guest}, ${lunch.branch}'),
      trailing: Text(formatDateTime(lunch.time)),
    ),
  );
}
