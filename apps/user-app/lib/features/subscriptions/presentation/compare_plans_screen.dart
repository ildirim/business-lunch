import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/state_views.dart';
import '../application/subscription_providers.dart';
import '../data/subscription_models.dart';

final _comparedPlansProvider = FutureProvider.autoDispose.family<List<Plan>, String>((ref, ids) {
  return Future.wait([for (final id in ids.split(',').where((s) => s.isNotEmpty)) ref.watch(planDetailProvider(id).future)]);
});

/// Side-by-side comparison: price, duration, limits and an inclusion matrix of every
/// restaurant / branch / menu covered by any of the plans.
class ComparePlansScreen extends ConsumerWidget {
  const ComparePlansScreen({super.key, required this.ids});
  final String ids;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final plans = ref.watch(_comparedPlansProvider(ids));
    return Scaffold(
      appBar: AppBar(title: Text(l.plansCompare)),
      body: AsyncBody(
        value: plans,
        onRetry: () => ref.invalidate(_comparedPlansProvider(ids)),
        builder: (p) => _CompareTable(plans: p),
      ),
    );
  }
}

class _CompareTable extends StatelessWidget {
  const _CompareTable({required this.plans});
  final List<Plan> plans;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final menus = <String, PlanMenu>{};
    for (final p in plans) {
      for (final m in p.menus) {
        menus[m.id] = m;
      }
    }
    final rows = menus.values.toList()
      ..sort((a, b) => '${a.branch.restaurant.name}${a.branch.name}${a.name}'.compareTo('${b.branch.restaurant.name}${b.branch.name}${b.name}'));
    Widget cell(String text, {bool bold = false}) => Padding(
      padding: const EdgeInsets.all(10),
      child: Text(text, style: bold ? const TextStyle(fontWeight: FontWeight.w700) : null),
    );
    Widget mark(bool yes) => Padding(
      padding: const EdgeInsets.all(10),
      child: Icon(
        yes ? Icons.check_circle : Icons.remove,
        color: yes ? theme.colorScheme.primary : theme.colorScheme.outline,
        semanticLabel: yes ? l.menuIncluded : l.menuUpgradeRequired,
      ),
    );
    TableRow row(String label, List<Widget> cells, {bool header = false}) => TableRow(
      decoration: header ? BoxDecoration(color: theme.colorScheme.surfaceContainerHigh) : null,
      children: [
        cell(label, bold: header),
        ...cells,
      ],
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Table(
          defaultColumnWidth: const IntrinsicColumnWidth(),
          border: TableBorder.symmetric(inside: BorderSide(color: theme.colorScheme.outlineVariant)),
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            row('', [for (final p in plans) cell(p.name, bold: true)], header: true),
            row(l.plansPrice, [for (final p in plans) cell(Fmt.money(p.price, p.currency))]),
            row(l.plansDurationLabel, [for (final p in plans) cell(l.plansDuration(p.durationMonths))]),
            row(l.plansLimitDaily, [for (final p in plans) cell(l.limit(p.dailyLunchLimit))]),
            row(l.plansLimitMonthly, [for (final p in plans) cell(l.limit(p.monthlyLunchLimit))]),
            row(l.plansLimitTotal, [for (final p in plans) cell(l.limit(p.totalLunchLimit))]),
            row(l.plansIncludedMenus, [for (final p in plans) cell(l.plansMenuCount(p.menus.length), bold: true)], header: true),
            for (final m in rows)
              row('${m.branch.restaurant.name} · ${m.branch.name}\n${m.name}', [for (final p in plans) mark(p.menus.any((x) => x.id == m.id))]),
          ],
        ),
      ),
    );
  }
}
