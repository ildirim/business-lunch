import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/application/session_controller.dart';
import '../../auth/data/auth_models.dart';
import '../data/branch_models.dart';

/// Authorized branches (from the API) with the active one marked.
class BranchesScreen extends ConsumerWidget {
  const BranchesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final session = ref.watch(sessionControllerProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.branchesTitle)),
      body: RefreshIndicator(
        onRefresh: () => ref.read(sessionControllerProvider.notifier).reloadBranches(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final b in session.branches)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    title: Text(b.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text('${b.addressLine}, ${b.city}'),
                    leading: Icon(
                      b.id == session.branchId ? Icons.radio_button_checked : Icons.storefront_outlined,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/more/branches/${b.id}'),
                  ),
                ),
              ),
            if (session.branches.length > 1)
              OutlinedButton.icon(onPressed: () => context.push('/more/branches/select'), icon: const Icon(Icons.swap_horiz), label: Text(l.branchChange)),
          ],
        ),
      ),
    );
  }
}

final _branchDetailProvider = FutureProvider.autoDispose.family<Branch, String>((ref, id) => ref.read(branchRepositoryProvider).get(id));

class BranchDetailScreen extends ConsumerStatefulWidget {
  const BranchDetailScreen({super.key, required this.branchId});
  final String branchId;

  @override
  ConsumerState<BranchDetailScreen> createState() => _BranchDetailScreenState();
}

class _BranchDetailScreenState extends ConsumerState<BranchDetailScreen> {
  bool _saving = false;

  Future<void> _toggle(Branch branch, bool value) async {
    final l = context.l10n;
    if (!value && !await confirmDialog(context, message: l.branchPauseConfirm, destructive: true)) return;
    setState(() => _saving = true);
    try {
      final updated = await ref.read(branchRepositoryProvider).setLunchAvailability(branch.id, value);
      ref.read(sessionControllerProvider.notifier).updateBranch(updated);
      ref.invalidate(_branchDetailProvider(branch.id));
    } catch (error) {
      if (mounted) showErrorSnack(context, error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final canOperate = ref.watch(sessionControllerProvider.select((s) => s.can(StaffPermissions.operateBranch)));
    final detail = ref.watch(_branchDetailProvider(widget.branchId));
    return Scaffold(
      appBar: AppBar(title: Text(detail.value?.name ?? '')),
      body: AsyncBody(
        value: detail,
        onRetry: () => ref.invalidate(_branchDetailProvider(widget.branchId)),
        builder: (b) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            InfoRow(label: l.branchAddress, value: [b.addressLine, b.district, b.city].whereType<String>().join(', ')),
            if (b.phone != null) InfoRow(label: l.branchPhone, value: b.phone!),
            const SizedBox(height: 8),
            StatusPill(
              label: b.isLunchAvailable ? '${l.branchLunchOn} · ${l.branchLunchHours(b.lunchStartTime, b.lunchEndTime)}' : l.branchLunchOff,
              color: b.isLunchAvailable ? AppColors.success : AppColors.danger,
              icon: Icons.schedule,
            ),
            // Branch operations are offered only to roles the API grants them to; it re-checks.
            if (canOperate) ...[
              const SizedBox(height: 12),
              Card(
                child: SwitchListTile(
                  key: const Key('branch.lunchToggle'),
                  title: Text(l.branchToggleLunch),
                  subtitle: Text(l.branchToggleHint),
                  value: b.isLunchAvailable,
                  onChanged: _saving ? null : (v) => _toggle(b, v),
                ),
              ),
            ],
            SectionHeader(title: l.branchOpeningHours),
            if (b.openingHours.isEmpty) Text(l.branchClosed),
            for (var day = 1; day <= 7; day++)
              InfoRow(
                label: l.weekday(day),
                value: b.openingHours.where((h) => h.day == day).map((h) => '${h.open}–${h.close}').join(', ').ifEmpty(l.branchClosed),
              ),
            const SizedBox(height: 16),
            OutlinedButton.icon(onPressed: () => context.push('/more/menus'), icon: const Icon(Icons.restaurant_menu), label: Text(l.menusTitle)),
          ],
        ),
      ),
    );
  }
}

extension on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}
