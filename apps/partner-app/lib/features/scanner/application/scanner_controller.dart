import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers.dart';
import '../../auth/application/session_controller.dart';
import '../data/qr_code_precheck.dart';
import '../data/scan_models.dart';

enum ScanPhase {
  /// Camera live, waiting for a code.
  ready,

  /// Getting this device's location (the API checks the scanner is at the branch).
  locating,

  /// The API is validating the code.
  verifying,

  /// The API accepted the code; waiting for the staff member to confirm.
  verified,

  /// The API is recording the redemption.
  confirming,

  /// Lunch recorded.
  redeemed,

  /// Rejected (by the API, or not a platform code at all).
  failed,
}

class ScanState {
  const ScanState({required this.phase, this.verification, this.confirmation, this.error, this.secondsLeft = 0, this.confirmRetryable = false});

  final ScanPhase phase;
  final ScanVerification? verification;
  final Confirmation? confirmation;
  final Object? error;

  /// Seconds left to confirm (the server's verification window).
  final int secondsLeft;

  /// The confirmation failed for a transient reason and can be retried with the same verification.
  final bool confirmRetryable;

  static const ready = ScanState(phase: ScanPhase.ready);

  bool get busy => phase == ScanPhase.locating || phase == ScanPhase.verifying || phase == ScanPhase.confirming;
}

/// A code was rejected before contacting the server because it is not a platform QR code.
class NotPlatformCode implements Exception {
  const NotPlatformCode();
}

/// Scan → verify (server) → confirm (server) workflow for the active branch.
///
/// * Validation happens only on the server. The app relays the scanned text and shows the result;
///   the local precheck only rejects text that is not a Business Lunch code at all.
/// * While a code is being handled, further detections are ignored (loading lock), and the same
///   code is not re-submitted right after a result.
/// * Confirmation is idempotent: a confirmation interrupted by the network is retried with the
///   same `verificationId`, and the server returns the original redemption instead of a second one.
class ScannerController extends Notifier<ScanState> {
  static const autoConfirmRetries = 2;
  static const duplicateWindow = Duration(seconds: 4);

  Timer? _countdown;
  String? _lastRaw;
  DateTime? _lastRawAt;

  @override
  ScanState build() {
    ref.onDispose(() => _countdown?.cancel());
    return ScanState.ready;
  }

  DateTime _now() => ref.read(clockProvider)();

  /// Called for every camera detection. Returns immediately when busy or for a repeated code.
  Future<void> onDetected(String? raw) async {
    if (state.phase != ScanPhase.ready || raw == null || raw.isEmpty) return;
    final now = _now();
    if (raw == _lastRaw && _lastRawAt != null && now.difference(_lastRawAt!) < duplicateWindow) return;
    _lastRaw = raw;
    _lastRawAt = now;

    final branchId = ref.read(activeBranchIdProvider);
    if (branchId == null) return;
    if (const QrCodePrecheck().check(raw) is QrPrecheckRejected) {
      await _fail(const NotPlatformCode());
      return;
    }

    state = const ScanState(phase: ScanPhase.locating);
    try {
      final location = await ref.read(locationServiceProvider).preciseFix();
      if (!ref.mounted) return;
      state = const ScanState(phase: ScanPhase.verifying);
      final verification = await ref.read(scanRepositoryProvider).scan(qrPayload: raw, branchId: branchId, scannerLocation: location);
      if (!ref.mounted) return;
      state = ScanState(phase: ScanPhase.verified, verification: verification, secondsLeft: _secondsLeft(verification));
      _countdown = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
      await ref.read(scanFeedbackProvider).success();
    } catch (error) {
      if (!ref.mounted) return;
      if (error is ApiException && (error.code == 'BRANCH_NOT_AUTHORIZED' || error.code == 'BRANCH_NOT_FOUND')) {
        unawaited(ref.read(sessionControllerProvider.notifier).reloadBranches().catchError((Object _) {}));
      }
      await _fail(error);
    }
  }

  int _secondsLeft(ScanVerification v) {
    final ms = v.verificationExpiresAt.difference(_now()).inMilliseconds;
    return ms <= 0 ? 0 : (ms / 1000).ceil();
  }

  void _tick() {
    final v = state.verification;
    if (v == null || state.phase != ScanPhase.verified) return;
    final left = _secondsLeft(v);
    if (left > 0) {
      state = ScanState(phase: ScanPhase.verified, verification: v, secondsLeft: left);
      return;
    }
    _countdown?.cancel();
    unawaited(_fail(const ApiException(statusCode: 410, code: 'VERIFICATION_EXPIRED', message: 'Verification expired')));
  }

  /// Confirms the verified lunch. Ignored unless a verification is on screen (no double submit).
  Future<void> confirm() async {
    final v = state.verification;
    final retrying = state.phase == ScanPhase.failed && state.confirmRetryable;
    if (v == null || (state.phase != ScanPhase.verified && !retrying)) return;
    _countdown?.cancel();
    state = ScanState(phase: ScanPhase.confirming, verification: v);
    Object? lastError;
    for (var attempt = 0; attempt <= autoConfirmRetries; attempt++) {
      try {
        final confirmation = await ref.read(scanRepositoryProvider).confirm(v.verificationId);
        if (!ref.mounted) return;
        state = ScanState(phase: ScanPhase.redeemed, verification: v, confirmation: confirmation);
        await ref.read(scanFeedbackProvider).success();
        return;
      } on ApiException catch (error) {
        lastError = error;
        // Only connection problems are retried automatically; the server's answers are final.
        final transient = error.isNetworkError || error.code == 'REDEMPTION_IN_PROGRESS';
        if (!transient) break;
        if (attempt < autoConfirmRetries) await Future<void>.delayed(Duration(milliseconds: 600 * (attempt + 1)));
      }
    }
    if (!ref.mounted) return;
    final retryable = lastError is ApiException && (lastError.isNetworkError || lastError.code == 'REDEMPTION_IN_PROGRESS');
    await _fail(lastError!, verification: v, confirmRetryable: retryable);
  }

  /// Abandons the current verification (the server's window simply lapses).
  void cancel() => next();

  /// Back to scanning for the next customer.
  void next() {
    _countdown?.cancel();
    state = ScanState.ready;
  }

  Future<void> _fail(Object error, {ScanVerification? verification, bool confirmRetryable = false}) async {
    _countdown?.cancel();
    state = ScanState(phase: ScanPhase.failed, error: error, verification: verification, confirmRetryable: confirmRetryable);
    await ref.read(scanFeedbackProvider).failure();
  }
}

final scannerControllerProvider = NotifierProvider.autoDispose<ScannerController, ScanState>(ScannerController.new);
