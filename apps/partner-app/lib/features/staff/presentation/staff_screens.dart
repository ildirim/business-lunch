import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/models/page.dart';
import '../../../core/providers.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/state_views.dart';
import '../data/staff_models.dart';

class _StaffSearch extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value;
}

final _staffSearchProvider = NotifierProvider.autoDispose<_StaffSearch, String>(_StaffSearch.new);

final staffListProvider = FutureProvider.autoDispose<PageResult<StaffMember>>((ref) {
  final search = ref.watch(_staffSearchProvider);
  return ref.read(staffRepositoryProvider).list(search: search.isEmpty ? null : search);
});

final staffMemberProvider = FutureProvider.autoDispose.family<StaffMember, String>((ref, id) => ref.read(staffRepositoryProvider).get(id));

Color _statusColor(String status) => status == 'ACTIVE' ? AppColors.success : AppColors.danger;

/// Read-only staff directory for OWNER / MANAGER. Account changes are an administrator task.
class StaffListScreen extends ConsumerStatefulWidget {
  const StaffListScreen({super.key});

  @override
  ConsumerState<StaffListScreen> createState() => _StaffListScreenState();
}

class _StaffListScreenState extends ConsumerState<StaffListScreen> {
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.staffTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              decoration: InputDecoration(hintText: l.staffSearch, prefixIcon: const Icon(Icons.search), isDense: true),
              onChanged: (v) {
                _debounce?.cancel();
                _debounce = Timer(const Duration(milliseconds: 400), () => ref.read(_staffSearchProvider.notifier).set(v.trim()));
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(l.staffReadOnlyNote, style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(
            child: AsyncBody(
              value: ref.watch(staffListProvider),
              onRetry: () => ref.invalidate(staffListProvider),
              builder: (page) => page.items.isEmpty
                  ? EmptyView(title: l.staffEmpty, icon: Icons.people_outline)
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        for (final s in page.items)
                          Card(
                            child: ListTile(
                              key: Key('staff.${s.id}'),
                              leading: CircleAvatar(child: Text(s.fullName.isEmpty ? '?' : s.fullName.characters.first)),
                              title: Text(s.fullName),
                              subtitle: Text('${l.role(s.role)} · ${s.branches.map((b) => b.name).join(', ')}'),
                              trailing: StatusPill(label: l.staffStatus(s.status), color: _statusColor(s.status)),
                              onTap: () => context.push('/more/staff/${s.id}'),
                            ),
                          ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class StaffDetailScreen extends ConsumerWidget {
  const StaffDetailScreen({super.key, required this.staffId});
  final String staffId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final member = ref.watch(staffMemberProvider(staffId));
    return Scaffold(
      appBar: AppBar(title: Text(member.value?.fullName ?? '')),
      body: AsyncBody(
        value: member,
        onRetry: () => ref.invalidate(staffMemberProvider(staffId)),
        builder: (s) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            InfoRow(label: l.profileRole, value: l.role(s.role), emphasize: true),
            InfoRow(label: l.branchPhone, value: s.phone),
            if (s.email != null) InfoRow(label: 'E-mail', value: s.email!),
            InfoRow(label: l.historyStatus, value: l.staffStatus(s.status)),
            InfoRow(label: '', value: s.lastLoginAt == null ? l.staffNeverLoggedIn : l.staffLastLogin(Fmt.dateTime(s.lastLoginAt!))),
            SectionHeader(title: l.staffBranches),
            for (final b in s.branches) ListTile(leading: const Icon(Icons.storefront_outlined), title: Text(b.name)),
            const SizedBox(height: 8),
            Text(l.staffReadOnlyNote, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
