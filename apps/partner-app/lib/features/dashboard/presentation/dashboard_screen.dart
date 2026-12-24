import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/application/session_controller.dart';
import '../../history/presentation/redemption_tile.dart';
import '../application/dashboard_providers.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  Future<void> _refresh(WidgetRef ref) {
    ref.invalidate(todayActivityProvider);
    ref.invalidate(todayStatisticsProvider);
    ref.invalidate(recentRedemptionsProvider);
    return ref.refresh(todayServedCountProvider.future);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final session = ref.watch(sessionControllerProvider);
    final staff = session.staff;
    final branch = session.branch;
    final activity = ref.watch(todayActivityProvider);
    final stats = ref.watch(todayStatisticsProvider);
    final served = ref.watch(todayServedCountProvider);
    final recent = ref.watch(recentRedemptionsProvider);
    final payout = stats.value?.totals.payableByCurrency;
    return Scaffold(
      appBar: AppBar(
        title: Text(staff?.restaurant.name ?? '', key: const Key('home.restaurant')),
        actions: [
          IconButton(tooltip: l.notificationsTitle, onPressed: () => context.push('/more/notifications'), icon: const Icon(Icons.notifications_outlined)),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Card(
                child: ListTile(
                  leading: const Icon(Icons.storefront_rounded),
                  title: Text(
                    branch?.name ?? '',
                    key: const Key('home.branch'),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    branch == null ? '' : (branch.isLunchAvailable ? l.branchLunchHours(branch.lunchStartTime, branch.lunchEndTime) : l.branchLunchOff),
                  ),
                  trailing: session.branches.length > 1
                      ? TextButton(onPressed: () => context.push('/more/branches/select'), child: Text(l.branchChange))
                      : null,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: FilledButton.icon(
                key: const Key('home.scan'),
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(64), backgroundColor: AppColors.accent, foregroundColor: Colors.black87),
                onPressed: () => unawaited(context.push('/scan')),
                icon: const Icon(Icons.qr_code_scanner_rounded, size: 30),
                label: Text(l.homeScanCta, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              ),
            ),
            SectionHeader(title: l.homeToday),
            if (activity.hasError) ErrorView(error: activity.error!, compact: true, onRetry: () => _refresh(ref)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.6,
                children: [
                  _Metric(
                    key: const Key('metric.redemptions'),
                    label: l.homeRedemptions,
                    value: served.value?.toString(),
                    icon: Icons.restaurant,
                    color: AppColors.brand,
                  ),
                  _Metric(
                    key: const Key('metric.success'),
                    label: l.homeSuccessfulScans,
                    value: activity.value?.scans.verified.toString(),
                    icon: Icons.verified,
                    color: AppColors.success,
                  ),
                  _Metric(
                    key: const Key('metric.failed'),
                    label: l.homeFailedScans,
                    value: activity.value?.failed.toString(),
                    icon: Icons.cancel_outlined,
                    color: AppColors.danger,
                  ),
                  _Metric(
                    key: const Key('metric.pending'),
                    label: l.homePending,
                    value: activity.value?.pendingConfirmations.toString(),
                    icon: Icons.hourglass_top,
                    color: AppColors.warning,
                  ),
                ],
              ),
            ),
            if (stats.value != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Card(
                  child: ListTile(
                    leading: const Icon(Icons.payments_outlined),
                    title: Text(l.homePayout),
                    trailing: Text(
                      payout == null || payout.isEmpty ? '0.00' : payout.map((p) => Fmt.money(p.payoutAmount, p.currency)).join(' · '),
                      key: const Key('metric.payout'),
                      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ),
            SectionHeader(
              title: l.homeRecent,
              trailing: TextButton(onPressed: () => context.go('/history'), child: Text(l.commonSeeAll)),
            ),
            switch (recent) {
              AsyncData(:final value) when value.items.isEmpty => Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Text(l.homeNoActivity)),
              AsyncData(:final value) => Column(
                children: [
                  for (final r in value.items)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      child: RedemptionTile(redemption: r),
                    ),
                ],
              ),
              AsyncError(:final error) => ErrorView(error: error, compact: true, onRetry: () => ref.invalidate(recentRedemptionsProvider)),
              _ => const Padding(padding: EdgeInsets.all(24), child: LoadingView()),
            },
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({super.key, required this.label, required this.value, required this.icon, required this.color});
  final String label;
  final String? value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: '$label: ${value ?? ''}',
      excludeSemantics: true,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color),
              Text(value ?? '–', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
