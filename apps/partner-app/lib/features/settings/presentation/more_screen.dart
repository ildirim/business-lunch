import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/locale_controller.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/application/session_controller.dart';
import '../../auth/data/auth_models.dart';

/// Branches, menus, staff (when permitted), notifications, profile, language and sign-out.
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final session = ref.watch(sessionControllerProvider);
    final staff = session.staff;
    final locale = ref.watch(localeControllerProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.moreTitle)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          if (staff != null)
            ListTile(
              leading: CircleAvatar(child: Text(staff.fullName.isEmpty ? '?' : staff.fullName.characters.first)),
              title: Text(staff.fullName, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${l.role(staff.role)} · ${staff.restaurant.name}'),
            ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.storefront_outlined),
            title: Text(l.branchesTitle),
            subtitle: Text(session.branch?.name ?? ''),
            onTap: () => context.push('/more/branches'),
          ),
          ListTile(leading: const Icon(Icons.restaurant_menu), title: Text(l.menusTitle), onTap: () => context.push('/more/menus')),
          if (session.can(StaffPermissions.readStaff))
            ListTile(
              key: const Key('more.staff'),
              leading: const Icon(Icons.people_outline),
              title: Text(l.staffTitle),
              onTap: () => context.push('/more/staff'),
            ),
          ListTile(leading: const Icon(Icons.notifications_outlined), title: Text(l.notificationsTitle), onTap: () => context.push('/more/notifications')),
          SectionHeader(title: l.profileLanguage),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<String>(
              segments: [
                ButtonSegment(
                  value: 'az',
                  label: Text(l.languageAz, overflow: TextOverflow.ellipsis),
                ),
                ButtonSegment(
                  value: 'en',
                  label: Text(l.languageEn, overflow: TextOverflow.ellipsis),
                ),
                ButtonSegment(
                  value: 'ru',
                  label: Text(l.languageRu, overflow: TextOverflow.ellipsis),
                ),
              ],
              selected: {locale.languageCode},
              onSelectionChanged: (s) => ref.read(localeControllerProvider.notifier).set(Locale(s.first)),
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton.icon(
              key: const Key('more.logout'),
              style: OutlinedButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error, minimumSize: const Size.fromHeight(52)),
              onPressed: () async {
                if (await confirmDialog(context, message: l.profileLogoutConfirm, confirmLabel: l.profileLogout, destructive: true)) {
                  await ref.read(sessionControllerProvider.notifier).logout();
                }
              },
              icon: const Icon(Icons.logout),
              label: Text(l.profileLogout),
            ),
          ),
        ],
      ),
    );
  }
}
