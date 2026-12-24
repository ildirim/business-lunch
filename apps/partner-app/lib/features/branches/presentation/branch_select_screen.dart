import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/application/session_controller.dart';

/// Lists only the branches the API reports as assigned; selecting one is confirmed by the API.
class BranchSelectScreen extends ConsumerStatefulWidget {
  const BranchSelectScreen({super.key, this.changing = false});

  /// Opened from settings to switch branch (rather than required after sign-in).
  final bool changing;

  @override
  ConsumerState<BranchSelectScreen> createState() => _BranchSelectScreenState();
}

class _BranchSelectScreenState extends ConsumerState<BranchSelectScreen> {
  String? _busyId;

  Future<void> _select(String id) async {
    if (_busyId != null) return;
    setState(() => _busyId = id);
    try {
      await ref.read(sessionControllerProvider.notifier).selectBranch(id);
      if (mounted && widget.changing) context.pop();
    } catch (error) {
      if (mounted) showErrorSnack(context, error);
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final session = ref.watch(sessionControllerProvider);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.branchSelectTitle),
        automaticallyImplyLeading: widget.changing,
        actions: [
          if (!widget.changing)
            IconButton(tooltip: l.profileLogout, icon: const Icon(Icons.logout), onPressed: ref.read(sessionControllerProvider.notifier).logout),
        ],
      ),
      body: session.branches.isEmpty
          ? EmptyView(
              title: l.branchNoneAssigned,
              icon: Icons.store_mall_directory_outlined,
              action: OutlinedButton(onPressed: () => ref.read(sessionControllerProvider.notifier).reloadBranches(), child: Text(l.commonRefresh)),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (session.staff != null) Text(session.staff!.restaurant.name, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(l.branchSelectBody, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 16),
                for (final b in session.branches)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      child: ListTile(
                        key: Key('branch.${b.id}'),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        leading: const Icon(Icons.storefront_outlined),
                        title: Text(b.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${b.addressLine}, ${b.city}'),
                            const SizedBox(height: 6),
                            StatusPill(
                              label: b.isLunchAvailable ? l.branchLunchHours(b.lunchStartTime, b.lunchEndTime) : l.branchLunchOff,
                              color: b.isLunchAvailable ? AppColors.success : AppColors.muted,
                              icon: Icons.schedule,
                            ),
                          ],
                        ),
                        trailing: _busyId == b.id
                            ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
                            : Icon(b.id == session.branchId ? Icons.radio_button_checked : Icons.radio_button_unchecked, color: theme.colorScheme.primary),
                        onTap: () => _select(b.id),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
