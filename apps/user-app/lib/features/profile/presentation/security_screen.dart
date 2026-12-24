import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../auth/application/session_controller.dart';

class SecurityScreen extends ConsumerWidget {
  const SecurityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final user = ref.watch(sessionControllerProvider).user;
    return Scaffold(
      appBar: AppBar(title: Text(l.securityTitle)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          ListTile(
            leading: const Icon(Icons.password),
            title: Text(l.securityChangePassword),
            subtitle: Text(l.securityChangePasswordHint),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(Uri(path: '/forgot-password', queryParameters: {if (user != null) 'login': user.email}).toString()),
          ),
          ListTile(
            leading: const Icon(Icons.phonelink_lock),
            title: Text(l.securityRebind),
            subtitle: Text(l.deviceBody),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/device/rebind'),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on_outlined),
                const SizedBox(width: 12),
                Expanded(child: Text(l.securityLocationNote, style: Theme.of(context).textTheme.bodyMedium)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
