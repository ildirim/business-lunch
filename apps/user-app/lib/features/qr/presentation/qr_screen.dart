import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../app/theme.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/state_views.dart';
import '../application/qr_controller.dart';

/// Shows the server-issued redemption code with a live countdown.
class QrScreen extends ConsumerWidget {
  const QrScreen({super.key, required this.branchId, required this.menuId});
  final String branchId;
  final String menuId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final provider = qrControllerProvider(QrRequest(branchId: branchId, menuId: menuId));
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final token = state.token;
    final theme = Theme.of(context);

    Widget body;
    switch (state.phase) {
      case QrPhase.locating:
      case QrPhase.generating:
        body = LoadingView(message: state.phase == QrPhase.locating ? l.qrLocating : l.qrGenerating);
      case QrPhase.failed:
        final error = describeError(l, state.error!);
        body = Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.qr_code_2_rounded, size: 64, color: theme.colorScheme.outline),
                const SizedBox(height: 16),
                Semantics(
                  liveRegion: true,
                  child: Text(error.message, key: const Key('qr.error'), textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
                ),
                const SizedBox(height: 20),
                ?errorActionButton(context, ref, error),
                if (error.action != ErrorAction.retry) ...[
                  const SizedBox(height: 8),
                  TextButton(onPressed: state.busy ? null : () => controller.generate(), child: Text(l.commonRetry)),
                ] else if (error.action == ErrorAction.retry)
                  FilledButton.icon(
                    key: const Key('qr.retry'),
                    onPressed: state.busy ? null : () => controller.generate(),
                    icon: const Icon(Icons.refresh),
                    label: Text(l.commonRetry),
                  ),
              ],
            ),
          ),
        );
      case QrPhase.redeemed:
        body = Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle_rounded, size: 96, color: AppColors.success),
              const SizedBox(height: 16),
              Semantics(
                liveRegion: true,
                child: Text(
                  l.qrRedeemedTitle,
                  key: const Key('qr.redeemed'),
                  style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 8),
              Text(l.qrRedeemedBody),
              if (token != null) Text('${token.menu.name} · ${token.branch.name}', style: theme.textTheme.bodySmall),
              const SizedBox(height: 24),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(200, 52)),
                onPressed: () => context.go('/home'),
                child: Text(l.qrDone),
              ),
            ],
          ),
        );
      case QrPhase.active:
      case QrPhase.scanned:
      case QrPhase.expired:
        final expired = state.phase == QrPhase.expired;
        final scanned = state.phase == QrPhase.scanned;
        final total = token?.ttlSeconds ?? 30;
        body = ListView(
          padding: const EdgeInsets.all(24),
          children: [
            if (token != null) ...[
              Text(
                token.menu.name,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                token.branch.name,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
            const SizedBox(height: 20),
            Center(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [BoxShadow(blurRadius: 24, color: Color(0x22000000))],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Opacity(
                      opacity: expired ? 0.12 : 1,
                      child: token == null
                          ? const SizedBox(width: 240, height: 240)
                          // The QR holds only the opaque server token: no name, phone or other personal data.
                          : QrImageView(
                              key: const Key('qr.image'),
                              data: token.qrPayload,
                              size: 240,
                              backgroundColor: Colors.white,
                              semanticsLabel: l.qrShowToStaff,
                            ),
                    ),
                    if (expired) const Icon(Icons.timer_off_outlined, size: 56, color: AppColors.muted),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (!expired && !scanned) ...[
              LinearProgressIndicator(value: total == 0 ? 0 : state.secondsLeft / total, minHeight: 6, borderRadius: BorderRadius.circular(3)),
              const SizedBox(height: 8),
              Semantics(
                liveRegion: state.secondsLeft <= 10,
                child: Text(l.qrExpiresIn(state.secondsLeft), key: const Key('qr.countdown'), textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
              ),
              const SizedBox(height: 4),
              Text(l.qrShowToStaff, textAlign: TextAlign.center),
              if (state.refreshedAutomatically) Text(l.qrAutoRefreshed, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
            ],
            if (scanned)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                  const SizedBox(width: 10),
                  Text(l.qrScanned, key: const Key('qr.scanned')),
                ],
              ),
            if (expired) ...[
              Semantics(
                liveRegion: true,
                child: Text(
                  l.qrExpired,
                  key: const Key('qr.expired'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Text(l.qrRefreshLimitReached, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
              const SizedBox(height: 16),
              FilledButton.icon(
                key: const Key('qr.generateAgain'),
                onPressed: () => controller.generate(),
                icon: const Icon(Icons.refresh),
                label: Text(l.qrGenerateAgain),
              ),
            ],
            const SizedBox(height: 24),
            Text(
              l.qrSecurityNote,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.qrTitle)),
      body: SafeArea(child: body),
    );
  }
}
