import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/session.dart';
import '../../core/widgets.dart';

typedef ServedMenu = ({String name, String items, String branch, String hours});

final menusProvider = FutureProvider.autoDispose<List<ServedMenu>>((ref) async {
  ref.watch(accountIdProvider);
  final rows = await ref.watch(apiClientProvider).get<List<dynamic>>('/partner/menus');
  return [
    for (final row in rows.cast<Json>())
      (
        name: row['name'] as String,
        items: [for (final item in row['items'] as List) (item as Json)['name']].join(', '),
        branch: (row['branch'] as Json)['name'] as String,
        hours: '${row['availableFrom']}-${row['availableUntil']}',
      ),
  ];
});

class MenusTab extends ConsumerWidget {
  const MenusTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncList<ServedMenu>(
    value: ref.watch(menusProvider),
    onRefresh: () async => ref.invalidate(menusProvider),
    emptyText: 'No lunch menus are set up yet.',
    itemBuilder: (context, menu) => ListTile(
      title: Text(menu.name),
      subtitle: Text([if (menu.items.isNotEmpty) menu.items, menu.branch].join('\n')),
      trailing: Text(menu.hours),
    ),
  );
}
