import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/application/session_controller.dart';
import '../application/scanner_controller.dart';
import '../data/scan_models.dart';
import 'scanner_camera.dart';

/// Full-screen scanner: camera with a large scan window; results slide up over it. After a
/// result, "Next customer" returns straight to scanning.
class ScannerScreen extends ConsumerWidget {
  const ScannerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final branch = ref.watch(sessionControllerProvider.select((s) => s.branch));
    final state = ref.watch(scannerControllerProvider);
    final controller = ref.read(scannerControllerProvider.notifier);
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(l.scanTitle),
        bottom: branch == null
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(28),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    l.scanBranch(branch.name),
                    key: const Key('scan.branch'),
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
              ),
      ),
      body: branch == null
          ? EmptyView(
              title: l.scanNoBranch,
              icon: Icons.store_outlined,
              action: FilledButton(onPressed: () => context.push('/more/branches/select'), child: Text(l.branchChange)),
            )
          : Stack(
              fit: StackFit.expand,
              children: [
                ref.watch(scannerCameraProvider).build(context, onDetected: controller.onDetected, paused: state.phase != ScanPhase.ready),
                if (state.phase == ScanPhase.ready) const _ScanWindow(),
                if (state.phase != ScanPhase.ready)
                  Positioned.fill(
                    child: ColoredBox(
                      color: Colors.black54,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: _ResultPanel(state: state),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _ScanWindow extends StatelessWidget {
  const _ScanWindow();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest.shortestSide * 0.78;
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.accent, width: 4),
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)),
                child: Text(
                  l.scanGuidance,
                  key: const Key('scan.guidance'),
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ResultPanel extends ConsumerWidget {
  const _ResultPanel({required this.state});
  final ScanState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final controller = ref.read(scannerControllerProvider.notifier);
    final theme = Theme.of(context);
    final Widget content = switch (state.phase) {
      ScanPhase.locating || ScanPhase.verifying || ScanPhase.confirming => Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: LoadingView(
          message: switch (state.phase) {
            ScanPhase.locating => l.scanLocating,
            ScanPhase.confirming => l.scanConfirming,
            _ => l.scanVerifying,
          },
        ),
      ),
      ScanPhase.verified => _VerifiedView(verification: state.verification!, secondsLeft: state.secondsLeft),
      ScanPhase.redeemed => _RedeemedView(confirmation: state.confirmation!),
      ScanPhase.failed => _FailedView(state: state),
      ScanPhase.ready => const SizedBox.shrink(),
    };
    return Material(
      color: theme.colorScheme.surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                content,
                if (state.phase == ScanPhase.verified) ...[
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    key: const Key('scan.confirm'),
                    style: FilledButton.styleFrom(backgroundColor: AppColors.success, minimumSize: const Size.fromHeight(60)),
                    onPressed: controller.confirm,
                    icon: const Icon(Icons.check_rounded, size: 28),
                    label: Text(l.scanConfirmLunch, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  ),
                  TextButton(key: const Key('scan.cancel'), onPressed: controller.cancel, child: Text(l.scanCancel)),
                ],
                if (state.phase == ScanPhase.redeemed || state.phase == ScanPhase.failed) ...[
                  const SizedBox(height: 16),
                  if (state.phase == ScanPhase.failed && state.confirmRetryable)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: FilledButton.icon(
                        key: const Key('scan.retryConfirm'),
                        onPressed: controller.confirm,
                        icon: const Icon(Icons.refresh),
                        label: Text(l.commonRetry),
                      ),
                    ),
                  if (state.phase == ScanPhase.failed && !state.confirmRetryable) ...[
                    ?errorActionButton(context, ref, describeError(l, state.error!)),
                    const SizedBox(height: 8),
                  ],
                  FilledButton.tonalIcon(
                    key: const Key('scan.next'),
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                    onPressed: controller.next,
                    icon: const Icon(Icons.qr_code_scanner_rounded),
                    label: Text(l.scanNext),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _VerifiedView extends StatelessWidget {
  const _VerifiedView({required this.verification, required this.secondsLeft});
  final ScanVerification verification;
  final int secondsLeft;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final v = verification;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Icon(Icons.verified_rounded, color: AppColors.success, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  l.scanVerifiedTitle,
                  key: const Key('scan.verified'),
                  style: theme.textTheme.titleLarge?.copyWith(color: AppColors.success, fontWeight: FontWeight.w800),
                ),
              ),
            ),
            StatusPill(label: l.scanValidFor(secondsLeft), color: secondsLeft <= 10 ? AppColors.danger : AppColors.warning, icon: Icons.timer_outlined),
          ],
        ),
        const SizedBox(height: 8),
        Text(l.scanVerifiedHint, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 12),
        Card(
          color: AppColors.success.withValues(alpha: 0.08),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  v.menu.name,
                  key: const Key('scan.menuName'),
                  style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                if (v.menu.description != null && v.menu.description!.isNotEmpty) Text(v.menu.description!, style: theme.textTheme.bodyMedium),
                if (v.menu.items.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(l.scanItems, style: theme.textTheme.labelLarge),
                  for (final item in v.menu.items)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        children: [
                          const Icon(Icons.check, size: 18),
                          const SizedBox(width: 6),
                          Expanded(child: Text(item.name, style: theme.textTheme.bodyLarge)),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        InfoRow(label: l.scanCustomer, value: v.customer.displayName, emphasize: true),
        InfoRow(label: l.scanPlan, value: v.subscription.planName),
        InfoRow(label: l.scanRestaurant, value: v.restaurant.name),
        InfoRow(label: l.scanBranchLabel, value: v.branch.name),
        InfoRow(label: l.scanRemainingToday, value: l.limit(v.remaining.today)),
      ],
    );
  }
}

class _RedeemedView extends StatelessWidget {
  const _RedeemedView({required this.confirmation});
  final Confirmation confirmation;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final r = confirmation.redemption;
    return Column(
      children: [
        const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 96),
        const SizedBox(height: 8),
        Semantics(
          liveRegion: true,
          child: Text(
            l.scanRedeemedTitle,
            key: const Key('scan.redeemed'),
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        const SizedBox(height: 4),
        Text(r.menuNameSnapshot, style: theme.textTheme.titleMedium),
        Text('${Fmt.time(r.redeemedAt)} · ${l.scanReference(r.transactionReference)}', style: theme.textTheme.bodySmall),
      ],
    );
  }
}

class _FailedView extends StatelessWidget {
  const _FailedView({required this.state});
  final ScanState state;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final message = state.error is NotPlatformCode ? l.scanNotOurCode : describeError(l, state.error!).message;
    return Column(
      children: [
        const Icon(Icons.cancel_rounded, color: AppColors.danger, size: 96),
        const SizedBox(height: 8),
        Text(
          l.scanFailedTitle,
          style: theme.textTheme.headlineSmall?.copyWith(color: AppColors.danger, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Semantics(
          liveRegion: true,
          child: Text(message, key: const Key('scan.error'), textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
        ),
      ],
    );
  }
}
