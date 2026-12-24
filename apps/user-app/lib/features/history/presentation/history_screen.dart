import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/state_views.dart';
import '../application/history_providers.dart';
import '../data/history_models.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 300) ref.read(historyProvider.notifier).loadMore();
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _pickDates() async {
    final filters = ref.read(historyFiltersProvider);
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 3),
      lastDate: now,
      initialDateRange: filters.from != null && filters.to != null ? DateTimeRange(start: filters.from!, end: filters.to!) : null,
    );
    if (range != null) ref.read(historyFiltersProvider.notifier).setDates(range.start, range.end);
  }

  Future<void> _pickRestaurant() async {
    final l = context.l10n;
    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => Consumer(
        builder: (context, ref, _) => switch (ref.watch(historyRestaurantOptionsProvider)) {
          AsyncData(:final value) => ListView(
            shrinkWrap: true,
            children: [
              ListTile(leading: const Icon(Icons.select_all), title: Text(l.historyAllRestaurants), onTap: () => Navigator.pop(sheet, '')),
              for (final r in value)
                ListTile(
                  leading: RestaurantLogo(name: r.name, url: r.logoUrl, size: 36),
                  title: Text(r.name),
                  onTap: () => Navigator.pop(sheet, r.id),
                ),
            ],
          ),
          AsyncError(:final error) => ErrorView(error: error, compact: true, onRetry: () => ref.invalidate(historyRestaurantOptionsProvider)),
          _ => const Padding(padding: EdgeInsets.all(32), child: LoadingView()),
        },
      ),
    );
    if (selected != null) ref.read(historyFiltersProvider.notifier).setRestaurant(selected.isEmpty ? null : selected);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final filters = ref.watch(historyFiltersProvider);
    final history = ref.watch(historyProvider);
    final restaurantName = filters.restaurantId == null
        ? null
        : ref.watch(historyRestaurantOptionsProvider).value?.where((r) => r.id == filters.restaurantId).firstOrNull?.name;
    return Scaffold(
      appBar: AppBar(title: Text(l.historyTitle)),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: InputChip(
                    key: const Key('history.dates'),
                    avatar: const Icon(Icons.date_range, size: 18),
                    label: Text(filters.from == null ? l.historyDates : '${Fmt.date(filters.from!)} – ${Fmt.date(filters.to!)}'),
                    selected: filters.from != null,
                    onPressed: _pickDates,
                    onDeleted: filters.from == null ? null : () => ref.read(historyFiltersProvider.notifier).setDates(null, null),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: InputChip(
                    key: const Key('history.restaurant'),
                    avatar: const Icon(Icons.storefront, size: 18),
                    label: Text(restaurantName ?? (filters.restaurantId == null ? l.historyAllRestaurants : l.historyRestaurant)),
                    selected: filters.restaurantId != null,
                    onPressed: _pickRestaurant,
                    onDeleted: filters.restaurantId == null ? null : () => ref.read(historyFiltersProvider.notifier).setRestaurant(null),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref.refresh(historyProvider.future),
              child: AsyncBody(
                value: history,
                onRetry: () => ref.invalidate(historyProvider),
                builder: (paged) {
                  if (paged.items.isEmpty) {
                    return ListView(
                      children: [
                        SizedBox(
                          height: 360,
                          child: EmptyView(title: l.historyEmpty, icon: Icons.receipt_long_outlined),
                        ),
                      ],
                    );
                  }
                  return ListView.separated(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: paged.items.length + (paged.hasMore || paged.moreError != null ? 1 : 0),
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      if (i == paged.items.length) {
                        if (paged.moreError != null) {
                          return ErrorView(error: paged.moreError!, compact: true, onRetry: ref.read(historyProvider.notifier).loadMore);
                        }
                        return Center(
                          child: paged.loadingMore
                              ? const Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator())
                              : TextButton(
                                  key: const Key('history.more'),
                                  onPressed: ref.read(historyProvider.notifier).loadMore,
                                  child: Text(l.commonLoadMore),
                                ),
                        );
                      }
                      return RedemptionTile(redemption: paged.items[i]);
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RedemptionTile extends StatelessWidget {
  const RedemptionTile({super.key, required this.redemption});
  final Redemption redemption;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final cancelled = redemption.status == 'CANCELLED';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RestaurantLogo(name: redemption.restaurant.name, url: redemption.restaurant.logoUrl, size: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(redemption.restaurant.name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  Text(redemption.branch.name, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Text(redemption.menuNameSnapshot, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 4),
                  Text(
                    '${Fmt.calendarDate(redemption.redemptionDate)} · ${Fmt.time(redemption.redeemedAt)}',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  Text(
                    l.historyReference(redemption.transactionReference),
                    style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            StatusPill(label: cancelled ? l.historyCancelled : l.historyCompleted, color: cancelled ? AppColors.danger : AppColors.success),
          ],
        ),
      ),
    );
  }
}
