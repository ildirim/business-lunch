import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/state_views.dart';
import '../../history/application/history_providers.dart';

/// Read-only list of the active branch's lunch menus with live availability.
class MenusScreen extends ConsumerWidget {
  const MenusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.menusTitle)),
      body: AsyncBody(
        value: ref.watch(branchMenusProvider),
        onRetry: () => ref.invalidate(branchMenusProvider),
        builder: (menus) => RefreshIndicator(
          onRefresh: () => ref.refresh(branchMenusProvider.future),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(l.menuReadOnlyNote, style: theme.textTheme.bodySmall),
              const SizedBox(height: 12),
              if (menus.isEmpty) EmptyView(title: l.menusEmpty, icon: Icons.no_meals_outlined),
              for (final m in menus)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    key: Key('menu.${m.id}'),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(m.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                              ),
                              StatusPill(
                                label: m.availability.availableNow ? l.menuAvailableNow : l.menuNotAvailable,
                                color: m.availability.availableNow ? AppColors.success : AppColors.muted,
                              ),
                            ],
                          ),
                          if (m.description != null && m.description!.isNotEmpty) Text(m.description!, style: theme.textTheme.bodySmall),
                          const SizedBox(height: 6),
                          Text(l.menuServed(l.weekdays(m.availableDays), m.startTime, m.endTime), style: theme.textTheme.labelLarge),
                          if (m.status != 'ACTIVE') Text(l.menuStatus(m.status), style: theme.textTheme.bodySmall),
                          if (!m.availability.availableNow)
                            for (final r in m.availability.reasons) Text('• ${l.availabilityReason(r)}', style: theme.textTheme.bodySmall),
                          if (m.items.isNotEmpty) ...[
                            const Divider(),
                            for (final item in m.items) Padding(padding: const EdgeInsets.symmetric(vertical: 2), child: Text('• ${item.name}')),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
