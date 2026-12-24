import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/state_views.dart';
import '../application/profile_providers.dart';

class DevicesScreen extends ConsumerWidget {
  const DevicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final devices = ref.watch(devicesProvider);
    final thisId = ref.watch(thisDeviceIdProvider).value;
    return Scaffold(
      appBar: AppBar(title: Text(l.devicesTitle)),
      body: AsyncBody(
        value: devices,
        onRetry: () => ref.invalidate(devicesProvider),
        builder: (list) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(leading: const Icon(Icons.info_outline), title: Text(l.devicesOnePolicy)),
            ),
            const SizedBox(height: 12),
            for (final d in list)
              Card(
                child: ListTile(
                  leading: Icon(d.platform == 'IOS' ? Icons.phone_iphone : Icons.phone_android),
                  title: Text(d.model ?? d.platform),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.devicesBoundAt(Fmt.dateTime(d.boundAt))),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 6,
                        children: [
                          if (d.deviceId == thisId) StatusPill(label: l.devicesThis, color: AppColors.brand),
                          StatusPill(
                            label: d.revokedAt == null ? l.devicesActive : l.devicesRevoked,
                            color: d.revokedAt == null ? AppColors.success : AppColors.muted,
                          ),
                        ],
                      ),
                    ],
                  ),
                  trailing: d.revokedAt != null
                      ? null
                      : TextButton(
                          onPressed: () async {
                            if (!await confirmDialog(context, message: l.devicesRevokeConfirm, confirmLabel: l.devicesRevoke, destructive: true)) return;
                            try {
                              await ref.read(authRepositoryProvider).revokeDevice(d.id);
                              ref.invalidate(devicesProvider);
                            } catch (error) {
                              if (context.mounted) showErrorSnack(context, error);
                            }
                          },
                          child: Text(l.devicesRevoke),
                        ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
