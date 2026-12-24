import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers.dart';
import '../../subscriptions/application/subscription_providers.dart';
import '../data/qr_models.dart';

enum QrPhase {
  /// Checking GPS permission and getting a precise fix.
  locating,

  /// Waiting for the API to issue a token.
  generating,

  /// A valid code is on screen.
  active,

  /// The cashier scanned the code; waiting for confirmation.
  scanned,

  /// Lunch recorded.
  redeemed,

  /// The code expired and will not be refreshed automatically any more.
  expired,

  /// Location or API failure; see [QrState.error].
  failed,
}

class QrState {
  const QrState({required this.phase, this.token, this.secondsLeft = 0, this.error, this.autoRefreshes = 0, this.refreshedAutomatically = false});

  final QrPhase phase;
  final QrToken? token;
  final int secondsLeft;
  final Object? error;
  final int autoRefreshes;
  final bool refreshedAutomatically;

  bool get busy => phase == QrPhase.locating || phase == QrPhase.generating;

  QrState copyWith({
    QrPhase? phase,
    QrToken? token,
    int? secondsLeft,
    Object? error,
    bool clearError = false,
    int? autoRefreshes,
    bool? refreshedAutomatically,
  }) => QrState(
    phase: phase ?? this.phase,
    token: token ?? this.token,
    secondsLeft: secondsLeft ?? this.secondsLeft,
    error: clearError ? null : error ?? this.error,
    autoRefreshes: autoRefreshes ?? this.autoRefreshes,
    refreshedAutomatically: refreshedAutomatically ?? this.refreshedAutomatically,
  );
}

class QrRequest {
  const QrRequest({required this.branchId, required this.menuId});
  final String branchId;
  final String menuId;

  @override
  bool operator ==(Object other) => other is QrRequest && other.branchId == branchId && other.menuId == menuId;

  @override
  int get hashCode => Object.hash(branchId, menuId);
}

/// Drives the redemption code for one branch + menu.
///
/// * Codes come only from `POST /qr/generate` (signed, 30 s, single use). Nothing is generated
///   on the device; the QR image shows the opaque `qrPayload` and no personal data.
/// * Each generation sends a fresh, precise location; the API re-checks the 200 m geofence.
/// * Only one generation request runs at a time.
/// * An expired code is replaced automatically at most [maxAutoRefreshes] times, then the user
///   has to ask for a new one; codes are never refreshed indefinitely.
/// * While a code is shown its status is polled so the screen confirms the redemption.
class QrController extends Notifier<QrState> {
  QrController(this.request);
  final QrRequest request;

  static const maxAutoRefreshes = 2;
  static const statusPollInterval = Duration(seconds: 2);

  Timer? _ticker;
  Timer? _poller;
  bool _inFlight = false;
  bool _polling = false;

  @override
  QrState build() {
    ref.onDispose(_stopTimers);
    unawaited(Future<void>.microtask(() => generate()));
    return const QrState(phase: QrPhase.locating);
  }

  /// Requests a new code. Ignored while a request is already running.
  Future<void> generate({bool automatic = false}) async {
    if (_inFlight) return;
    _inFlight = true;
    _stopTimers();
    state = state.copyWith(phase: QrPhase.locating, clearError: true, refreshedAutomatically: false, autoRefreshes: automatic ? null : 0);
    try {
      final fix = await ref.read(locationServiceProvider).preciseFix();
      if (!ref.mounted) return;
      state = state.copyWith(phase: QrPhase.generating);
      final token = await ref.read(qrRepositoryProvider).generate(branchId: request.branchId, menuId: request.menuId, location: fix);
      if (!ref.mounted) return;
      state = state.copyWith(
        phase: QrPhase.active,
        token: token,
        secondsLeft: _secondsLeft(token),
        autoRefreshes: automatic ? state.autoRefreshes + 1 : 0,
        refreshedAutomatically: automatic,
      );
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
      _poller = Timer.periodic(statusPollInterval, (_) => _pollStatus());
    } catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(phase: QrPhase.failed, error: error);
      if (error is ApiException && _subscriptionChanged(error.code)) ref.invalidate(mySubscriptionsProvider);
    } finally {
      _inFlight = false;
    }
  }

  int _secondsLeft(QrToken token) {
    final left = token.expiresAt.difference(ref.read(clockProvider)()).inMilliseconds;
    return left <= 0 ? 0 : (left / 1000).ceil();
  }

  void _tick() {
    final token = state.token;
    if (token == null || state.phase != QrPhase.active) return;
    final left = _secondsLeft(token);
    if (left > 0) {
      state = state.copyWith(secondsLeft: left);
      return;
    }
    _stopTimers();
    if (state.autoRefreshes < maxAutoRefreshes) {
      unawaited(generate(automatic: true));
    } else {
      state = state.copyWith(phase: QrPhase.expired, secondsLeft: 0);
    }
  }

  Future<void> _pollStatus() async {
    final token = state.token;
    if (token == null || _polling) return;
    _polling = true;
    try {
      final status = await ref.read(qrRepositoryProvider).status(token.tokenId);
      if (!ref.mounted || state.token?.tokenId != token.tokenId) return;
      switch (status.status) {
        case 'REDEEMED':
          _stopTimers();
          state = state.copyWith(phase: QrPhase.redeemed);
          ref.invalidate(mySubscriptionsProvider);
        case 'SCANNED':
        case 'PROCESSING':
          // The cashier has the code: stop the countdown and never replace it automatically.
          _ticker?.cancel();
          state = state.copyWith(phase: QrPhase.scanned);
        case 'EXPIRED':
        case 'REVOKED':
        case 'FAILED':
          if (state.phase == QrPhase.scanned) {
            _stopTimers();
            state = state.copyWith(phase: QrPhase.expired, secondsLeft: 0);
          }
      }
    } catch (_) {
      // A missed poll is harmless; the next one retries.
    } finally {
      _polling = false;
    }
  }

  bool _subscriptionChanged(String code) => const {
    'NO_ACTIVE_SUBSCRIPTION',
    'SUBSCRIPTION_NOT_ACTIVE',
    'DAILY_LIMIT_REACHED',
    'MONTHLY_LIMIT_REACHED',
    'TOTAL_LIMIT_REACHED',
    'MENU_NOT_IN_PLAN',
  }.contains(code);

  void _stopTimers() {
    _ticker?.cancel();
    _poller?.cancel();
    _ticker = null;
    _poller = null;
  }
}

final qrControllerProvider = NotifierProvider.autoDispose.family<QrController, QrState, QrRequest>(QrController.new);
