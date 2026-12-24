import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/bar_chart.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/application/session_controller.dart';
import '../../auth/data/auth_models.dart';
import '../application/statistics_providers.dart';
import '../data/statistics_models.dart';

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final allowed = ref.watch(sessionControllerProvider.select((s) => s.can(StaffPermissions.readReports)));
    return Scaffold(
      appBar: AppBar(title: Text(l.statsTitle)),
      body: !allowed
          ? EmptyView(title: l.statsRestricted, icon: Icons.lock_outline)
          : AsyncBody(
              value: ref.watch(statisticsOverviewProvider),
              onRetry: () => ref.invalidate(statisticsOverviewProvider),
              builder: (o) => RefreshIndicator(
                onRefresh: () => ref.refresh(statisticsOverviewProvider.future),
                child: _Overview(overview: o, now: ref.read(clockProvider)()),
              ),
            ),
    );
  }
}

String _payout(RedemptionStatistics s) =>
    s.totals.payableByCurrency.isEmpty ? '0.00' : s.totals.payableByCurrency.map((p) => Fmt.money(p.payoutAmount, p.currency)).join(' · ');

class _Overview extends StatelessWidget {
  const _Overview({required this.overview, required this.now});
  final StatisticsOverview overview;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final byDate = {for (final d in overview.last30.byDay) d.date: d.count};
    final range = DateRange.lastDays(now, 30);
    final series = [
      for (var i = 0; i < 30; i++)
        () {
          final day = range.from.add(Duration(days: i));
          return BarDatum('${day.day}', byDate[Dates.iso(day)] ?? 0);
        }(),
    ];
    TableRow periodRow(String label, RedemptionStatistics s, LocalKey key) => TableRow(
      key: key,
      children: [
        Padding(padding: const EdgeInsets.all(10), child: Text(label)),
        Padding(
          padding: const EdgeInsets.all(10),
          child: Text(
            '${s.totals.completed}',
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(10),
          child: Text(_payout(s), textAlign: TextAlign.end),
        ),
      ],
    );
    return ListView(
      padding: const EdgeInsets.only(bottom: 96),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Card(
            child: Table(
              columnWidths: const {0: FlexColumnWidth(1.2), 1: FlexColumnWidth(), 2: FlexColumnWidth(1.4)},
              children: [
                TableRow(
                  decoration: BoxDecoration(color: theme.colorScheme.surfaceContainerHigh),
                  children: [
                    const SizedBox(),
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Text(l.statsRedemptions, textAlign: TextAlign.end, style: theme.textTheme.labelLarge),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Text(l.statsPayout, textAlign: TextAlign.end, style: theme.textTheme.labelLarge),
                    ),
                  ],
                ),
                periodRow(l.statsToday, overview.today, const ValueKey('stats.today')),
                periodRow(l.statsWeek, overview.week, const ValueKey('stats.week')),
                periodRow(l.statsMonth, overview.month, const ValueKey('stats.month')),
              ],
            ),
          ),
        ),
        SectionHeader(title: l.statsDaily),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SimpleBarChart(data: series, labelEvery: 5),
        ),
        SectionHeader(title: l.statsTopMenus),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: overview.month.topMenus.isEmpty ? Text(l.statsNoData) : RankedBars(data: [for (final m in overview.month.topMenus) BarDatum(m.name, m.count)]),
        ),
        SectionHeader(title: '${l.statsFailed}: ${overview.failures30.failed}'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: overview.failures30.failedByCode.isEmpty
              ? Text(l.statsNoData)
              : RankedBars(
                  color: AppColors.danger,
                  data: [
                    for (final c in overview.failures30.failedByCode)
                      BarDatum(describeError(l, ApiException(statusCode: 422, code: c.code, message: c.code)).message, c.count),
                  ],
                ),
        ),
      ],
    );
  }
}
