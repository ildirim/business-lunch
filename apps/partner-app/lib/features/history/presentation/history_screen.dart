import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/state_views.dart';
import '../application/history_providers.dart';
import 'redemption_tile.dart';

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

  Future<void> _pickCustom() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(context: context, firstDate: DateTime(now.year - 2), lastDate: now);
    if (range != null) ref.read(historyFiltersProvider.notifier).setCustom(DateRange(Dates.day(range.start), Dates.day(range.end)));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final filters = ref.watch(historyFiltersProvider);
    final history = ref.watch(historyProvider);
    final menus = ref.watch(branchMenusProvider).value ?? const [];
    final notifier = ref.read(historyFiltersProvider.notifier);
    final presets = [
      (PeriodPreset.today, l.historyToday),
      (PeriodPreset.yesterday, l.historyYesterday),
      (PeriodPreset.last7, l.historyLast7),
      (PeriodPreset.last30, l.historyLast30),
    ];
    final customLabel = filters.preset == PeriodPreset.custom && filters.custom != null
        ? '${Fmt.date(filters.custom!.from)} – ${Fmt.date(filters.custom!.to)}'
        : l.historyCustom;
    return Scaffold(
      appBar: AppBar(title: Text(l.historyTitle)),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                for (final (preset, label) in presets)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      key: Key('period.${preset.name}'),
                      label: Text(label),
                      selected: filters.preset == preset,
                      onSelected: (_) => notifier.setPreset(preset),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    key: const Key('period.custom'),
                    avatar: const Icon(Icons.date_range, size: 18),
                    label: Text(customLabel),
                    selected: filters.preset == PeriodPreset.custom,
                    onSelected: (_) => _pickCustom(),
                  ),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: PopupMenuButton<String>(
                    key: const Key('filter.menu'),
                    tooltip: l.historyMenu,
                    onSelected: (v) => notifier.setMenu(v.isEmpty ? null : v),
                    itemBuilder: (_) => [
                      PopupMenuItem(value: '', child: Text(l.historyAllMenus)),
                      for (final m in menus) PopupMenuItem(value: m.id, child: Text(m.name)),
                    ],
                    child: Chip(
                      avatar: const Icon(Icons.restaurant_menu, size: 18),
                      label: Text(menus.where((m) => m.id == filters.menuId).firstOrNull?.name ?? l.historyAllMenus),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: PopupMenuButton<String>(
                    key: const Key('filter.status'),
                    tooltip: l.historyStatus,
                    onSelected: (v) => notifier.setStatus(v.isEmpty ? null : v),
                    itemBuilder: (_) => [
                      PopupMenuItem(value: '', child: Text(l.commonAll)),
                      PopupMenuItem(value: 'COMPLETED', child: Text(l.historyCompleted)),
                      PopupMenuItem(value: 'CANCELLED', child: Text(l.historyCancelled)),
                    ],
                    child: Chip(
                      avatar: const Icon(Icons.filter_list, size: 18),
                      label: Text(switch (filters.status) {
                        'COMPLETED' => l.historyCompleted,
                        'CANCELLED' => l.historyCancelled,
                        _ => l.historyStatus,
                      }),
                    ),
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
                          height: 320,
                          child: EmptyView(title: l.historyEmpty, icon: Icons.receipt_long_outlined),
                        ),
                      ],
                    );
                  }
                  return ListView.separated(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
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
