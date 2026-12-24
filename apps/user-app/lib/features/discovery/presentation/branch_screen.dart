import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/state_views.dart';
import '../application/discovery_providers.dart';
import '../data/discovery_models.dart';
import 'discovery_widgets.dart';

/// A branch with its lunch menus. The user picks a menu that is included in the plan and served
/// right now, then generates the QR code for this branch + menu.
class BranchScreen extends ConsumerStatefulWidget {
  const BranchScreen({super.key, required this.branchId});
  final String branchId;

  @override
  ConsumerState<BranchScreen> createState() => _BranchScreenState();
}

class _BranchScreenState extends ConsumerState<BranchScreen> {
  String? _selected;

  Future<void> _refresh() {
    ref.invalidate(branchDetailProvider(widget.branchId));
    return ref.refresh(branchMenusProvider(widget.branchId).future);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final branch = ref.watch(branchDetailProvider(widget.branchId));
    final menus = ref.watch(branchMenusProvider(widget.branchId));
    final redeemable = menus.value?.items.where((m) => m.isRedeemable).toList() ?? const <MenuView>[];
    // A selection that is no longer redeemable (e.g. lunch hours ended) is dropped.
    final selected = redeemable.any((m) => m.id == _selected) ? _selected : (redeemable.length == 1 ? redeemable.first.id : null);
    return Scaffold(
      appBar: AppBar(title: Text(branch.value?.restaurant.name ?? '')),
      body: AsyncBody(
        value: branch,
        onRetry: () => ref.invalidate(branchDetailProvider(widget.branchId)),
        builder: (b) => RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 120),
            children: [
              _BranchHeader(branch: b),
              SectionHeader(title: l.branchMenus, subtitle: redeemable.isNotEmpty ? l.menuSelect : null),
              switch (menus) {
                AsyncData(:final value) when value.items.isEmpty => EmptyView(title: l.branchNoMenus, icon: Icons.no_meals_outlined),
                AsyncData(:final value) => Column(
                  children: [
                    for (final m in value.items)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        child: MenuCard(
                          key: Key('menu.${m.id}'),
                          menu: m,
                          selected: m.id == selected,
                          onSelect: m.isRedeemable ? () => setState(() => _selected = m.id) : null,
                          onTap: () => context.push('/menus/${m.id}?branchId=${widget.branchId}'),
                        ),
                      ),
                  ],
                ),
                AsyncError(:final error) => ErrorView(error: error, compact: true, onRetry: () => ref.invalidate(branchMenusProvider(widget.branchId))),
                _ => const Padding(padding: EdgeInsets.all(32), child: LoadingView()),
              },
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            key: const Key('branch.getQr'),
            onPressed: selected == null ? null : () => context.push('/qr?branchId=${widget.branchId}&menuId=$selected'),
            icon: const Icon(Icons.qr_code_2_rounded),
            label: Text(l.menuGetQr),
          ),
        ),
      ),
    );
  }
}

class _BranchHeader extends StatelessWidget {
  const _BranchHeader({required this.branch});
  final BranchDetail branch;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final days = [l.weekdayShort1, l.weekdayShort2, l.weekdayShort3, l.weekdayShort4, l.weekdayShort5, l.weekdayShort6, l.weekdayShort7];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              RestaurantLogo(name: branch.restaurant.name, url: branch.restaurant.logoUrl, size: 56),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(branch.name, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                    Text('${branch.addressLine}, ${branch.city}', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (branch.distanceMeters != null) StatusPill(label: l.distance(branch.distanceMeters!), color: AppColors.brand, icon: Icons.near_me),
              StatusPill(
                label: branch.isLunchAvailable ? l.lunchHours(branch.lunchStartTime, branch.lunchEndTime) : l.branchNoLunch,
                color: branch.isLunchAvailable ? AppColors.success : AppColors.muted,
                icon: Icons.schedule,
              ),
              if (branch.phone != null) StatusPill(label: branch.phone!, color: AppColors.muted, icon: Icons.phone),
            ],
          ),
          if (branch.openingHours.isNotEmpty)
            Theme(
              data: theme.copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text(l.branchOpeningHours, style: theme.textTheme.titleSmall),
                children: [
                  for (final h in [...branch.openingHours]..sort((a, b) => a.day.compareTo(b.day)))
                    InfoRow(label: h.day >= 1 && h.day <= 7 ? days[h.day - 1] : '${h.day}', value: '${h.open}–${h.close}'),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
