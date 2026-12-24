import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/models/page.dart';
import '../../../core/providers.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/state_views.dart';
import '../data/notification_models.dart';

final notificationsProvider = FutureProvider.autoDispose<PageResult<AppNotification>>((ref) => ref.read(notificationRepositoryProvider).list());

IconData _icon(String template) => switch (template) {
  'BRANCH_LUNCH_AVAILABILITY_CHANGED' => Icons.storefront_outlined,
  'MENU_AVAILABILITY_CHANGED' => Icons.restaurant_menu,
  'PLATFORM_ANNOUNCEMENT' => Icons.campaign_outlined,
  _ => Icons.notifications_outlined,
};

/// In-app inbox: platform announcements, branch status and menu changes, operational messages.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.notificationsTitle)),
      body: AsyncBody(
        value: ref.watch(notificationsProvider),
        onRetry: () => ref.invalidate(notificationsProvider),
        builder: (page) => page.items.isEmpty
            ? EmptyView(title: l.notificationsEmpty, icon: Icons.notifications_none)
            : RefreshIndicator(
                onRefresh: () => ref.refresh(notificationsProvider.future),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    for (final n in page.items)
                      Card(
                        child: ListTile(
                          leading: Icon(_icon(n.template)),
                          title: Text(n.title, style: TextStyle(fontWeight: n.readAt == null ? FontWeight.w700 : FontWeight.w400)),
                          subtitle: Text('${n.body}\n${Fmt.dateTime(n.createdAt)}'),
                          isThreeLine: true,
                          onTap: n.readAt != null
                              ? null
                              : () async {
                                  try {
                                    await ref.read(notificationRepositoryProvider).markRead(n.id);
                                    ref.invalidate(notificationsProvider);
                                  } catch (error) {
                                    if (context.mounted) showErrorSnack(context, error);
                                  }
                                },
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}
