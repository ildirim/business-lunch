import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/maps/geo_point.dart';
import '../../../core/maps/map_provider.dart';
import '../../../core/widgets/state_views.dart';
import '../application/discovery_providers.dart';
import '../data/discovery_models.dart';
import '../data/discovery_repository.dart';
import 'discovery_widgets.dart';

/// Default map centre when the user's position is unknown (Baku).
const _fallbackCenter = GeoPoint(40.4093, 49.8671);

class DiscoveryScreen extends ConsumerStatefulWidget {
  const DiscoveryScreen({super.key});

  @override
  ConsumerState<DiscoveryScreen> createState() => _DiscoveryScreenState();
}

class _DiscoveryScreenState extends ConsumerState<DiscoveryScreen> {
  late final _search = TextEditingController(text: ref.read(discoveryFiltersProvider).search);
  final _scroll = ScrollController();
  Timer? _debounce;
  bool _map = false;
  GeoBounds? _visible;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 300) ref.read(discoveryResultsProvider.notifier).loadMore();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _update(DiscoveryFilters Function(DiscoveryFilters) change) => ref.read(discoveryFiltersProvider.notifier).update(change);

  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () => _update((f) => f.copyWith(search: value.trim())));
  }

  void _openRestaurant(RestaurantSummary r) => context.push('/restaurants/${r.id}');

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final filters = ref.watch(discoveryFiltersProvider);
    final results = ref.watch(discoveryResultsProvider);
    final location = ref.watch(currentLocationProvider);
    final noLocation = location.hasValue && location.value == null && filters.area == DiscoveryArea.nearMe;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.discoverTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: false, icon: const Icon(Icons.view_list_rounded), tooltip: l.discoverList),
                ButtonSegment(value: true, icon: const Icon(Icons.map_outlined), tooltip: l.discoverMap),
              ],
              selected: {_map},
              onSelectionChanged: (s) => setState(() => _map = s.first),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(116),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: TextField(
                  key: const Key('discover.search'),
                  controller: _search,
                  onChanged: _onSearch,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: l.discoverSearchHint,
                    prefixIcon: const Icon(Icons.search),
                    isDense: true,
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: l.commonReset,
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _search.clear();
                              _update((f) => f.copyWith(search: ''));
                            },
                          ),
                  ),
                ),
              ),
              SizedBox(
                height: 48,
                child: _FilterBar(filters: filters, onChange: _update),
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          if (noLocation)
            MaterialBanner(
              content: Text(l.homeLocationOff),
              leading: const Icon(Icons.location_off_outlined),
              actions: [TextButton(onPressed: () => ref.invalidate(currentLocationProvider), child: Text(l.commonRetry))],
            ),
          Expanded(
            child: _map
                ? _MapView(
                    results: results,
                    center: ref.watch(currentPointProvider) ?? _fallbackCenter,
                    showMyLocation: ref.watch(currentPointProvider) != null,
                    onBounds: (b) => _visible = b,
                    onSearchArea: () {
                      final bounds = _visible;
                      if (bounds != null) _update((f) => f.copyWith(area: DiscoveryArea.mapArea, bounds: bounds));
                    },
                    onOpen: _openRestaurant,
                  )
                : RefreshIndicator(
                    onRefresh: () {
                      ref.invalidate(currentLocationProvider);
                      return ref.refresh(discoveryResultsProvider.future);
                    },
                    child: AsyncBody(
                      value: results,
                      onRetry: () => ref.invalidate(discoveryResultsProvider),
                      builder: (data) {
                        if (data.paged.items.isEmpty) {
                          return ListView(
                            children: [
                              SizedBox(
                                height: 360,
                                child: EmptyView(title: l.discoverEmpty, body: l.discoverEmptyBody, icon: Icons.search_off),
                              ),
                            ],
                          );
                        }
                        final paged = data.paged;
                        return ListView.separated(
                          controller: _scroll,
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                          itemCount: paged.items.length + (paged.hasMore || paged.moreError != null ? 1 : 0),
                          separatorBuilder: (_, _) => const SizedBox(height: 12),
                          itemBuilder: (context, i) {
                            if (i == paged.items.length) {
                              if (paged.moreError != null) {
                                return ErrorView(error: paged.moreError!, compact: true, onRetry: ref.read(discoveryResultsProvider.notifier).loadMore);
                              }
                              return const Padding(
                                padding: EdgeInsets.all(16),
                                child: Center(child: CircularProgressIndicator()),
                              );
                            }
                            final r = paged.items[i];
                            return RestaurantCard(restaurant: r, onTap: () => _openRestaurant(r));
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

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.filters, required this.onChange});
  final DiscoveryFilters filters;
  final void Function(DiscoveryFilters Function(DiscoveryFilters)) onChange;

  Future<void> _pickArea(BuildContext context) async {
    final l = context.l10n;
    final cityController = TextEditingController(text: filters.city);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheet) => Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 24 + MediaQuery.viewInsetsOf(sheet).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              leading: const Icon(Icons.near_me_outlined),
              title: Text(l.discoverAreaNearMe),
              selected: filters.area == DiscoveryArea.nearMe,
              onTap: () {
                onChange((f) => f.copyWith(area: DiscoveryArea.nearMe));
                Navigator.pop(sheet);
              },
            ),
            if (filters.area == DiscoveryArea.nearMe)
              Wrap(
                spacing: 8,
                children: [
                  for (final km in const [1.0, 3.0, 5.0, 10.0, 25.0])
                    ChoiceChip(
                      label: Text(l.discoverRadius(km.toStringAsFixed(0))),
                      selected: filters.radiusKm == km,
                      onSelected: (_) {
                        onChange((f) => f.copyWith(radiusKm: km));
                        Navigator.pop(sheet);
                      },
                    ),
                ],
              ),
            const Divider(),
            Text(l.discoverAreaCity, style: Theme.of(sheet).textTheme.titleSmall),
            const SizedBox(height: 8),
            TextField(
              controller: cityController,
              decoration: InputDecoration(hintText: l.discoverCityHint, prefixIcon: const Icon(Icons.location_city)),
              textInputAction: TextInputAction.search,
              onSubmitted: (value) {
                if (value.trim().isEmpty) return;
                onChange((f) => f.copyWith(area: DiscoveryArea.city, city: value.trim()));
                Navigator.pop(sheet);
              },
            ),
            const SizedBox(height: 12),
            FilledButton.tonal(
              onPressed: () {
                if (cityController.text.trim().isEmpty) return;
                onChange((f) => f.copyWith(area: DiscoveryArea.city, city: cityController.text.trim()));
                Navigator.pop(sheet);
              },
              child: Text(l.commonApply),
            ),
          ],
        ),
      ),
    );
    cityController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final areaLabel = switch (filters.area) {
      DiscoveryArea.nearMe => '${l.discoverAreaNearMe} · ${filters.radiusKm.toStringAsFixed(0)} km',
      DiscoveryArea.city => filters.city,
      DiscoveryArea.mapArea => l.discoverAreaMap,
    };
    final sort = filters.sort ?? RestaurantSort.distance;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: ActionChip(avatar: const Icon(Icons.place_outlined, size: 18), label: Text(areaLabel), onPressed: () => _pickArea(context)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: FilterChip(
              key: const Key('filter.eligible'),
              label: Text(l.discoverEligibleOnly),
              selected: filters.eligibleOnly,
              onSelected: (v) => onChange((f) => f.copyWith(eligibleOnly: v)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: FilterChip(
              key: const Key('filter.available'),
              label: Text(l.discoverAvailableNow),
              selected: filters.availableNow,
              onSelected: (v) => onChange((f) => f.copyWith(availableNow: v)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: PopupMenuButton<RestaurantSort>(
              tooltip: l.discoverSort,
              initialValue: sort,
              onSelected: (v) => onChange((f) => f.copyWith(sort: v)),
              itemBuilder: (_) => [
                PopupMenuItem(value: RestaurantSort.distance, child: Text(l.discoverSortDistance)),
                PopupMenuItem(value: RestaurantSort.name, child: Text(l.discoverSortName)),
              ],
              child: Chip(avatar: const Icon(Icons.sort, size: 18), label: Text(sort == RestaurantSort.distance ? l.discoverSortDistance : l.discoverSortName)),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapView extends ConsumerWidget {
  const _MapView({
    required this.results,
    required this.center,
    required this.showMyLocation,
    required this.onBounds,
    required this.onSearchArea,
    required this.onOpen,
  });
  final AsyncValue<DiscoveryResults> results;
  final GeoPoint center;
  final bool showMyLocation;
  final void Function(GeoBounds) onBounds;
  final VoidCallback onSearchArea;
  final void Function(RestaurantSummary) onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final items = results.value?.paged.items ?? const <RestaurantSummary>[];
    final byId = {for (final r in items) r.id: r};
    final markers = [
      for (final r in items)
        if (r.nearestBranch != null)
          MapMarker(
            id: r.id,
            position: GeoPoint(r.nearestBranch!.latitude, r.nearestBranch!.longitude),
            title: r.name,
            subtitle: '${r.nearestBranch!.name} · ${l.eligibleMenus(r.eligibleMenuCount)}',
          ),
    ];
    return Stack(
      children: [
        Positioned.fill(
          child: ref
              .watch(mapProviderProvider)
              .buildMap(
                initialCenter: center,
                initialZoom: 13,
                markers: markers,
                showMyLocation: showMyLocation,
                onCameraIdle: onBounds,
                onMarkerTap: (m) {
                  final r = byId[m.id];
                  if (r != null) onOpen(r);
                },
              ),
        ),
        Positioned(
          top: 12,
          left: 0,
          right: 0,
          child: Center(
            child: FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
              onPressed: onSearchArea,
              icon: const Icon(Icons.travel_explore),
              label: Text(l.discoverSearchThisArea),
            ),
          ),
        ),
        if (results.isLoading) const Positioned(top: 64, left: 0, right: 0, child: Center(child: CircularProgressIndicator())),
        if (results.hasError)
          Positioned(
            bottom: 16,
            left: 16,
            right: 16,
            child: Card(
              child: ErrorView(error: results.error!, compact: true, onRetry: () => ref.invalidate(discoveryResultsProvider)),
            ),
          ),
      ],
    );
  }
}
