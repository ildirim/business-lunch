import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/paged.dart';
import '../../../core/payments/payment_gateway.dart';
import '../../../core/providers.dart';
import '../data/subscription_models.dart';

/// Active and pending subscription, as the server sees them (the only source of truth).
final mySubscriptionsProvider = FutureProvider<MySubscriptions>((ref) => ref.read(subscriptionRepositoryProvider).mine());

final plansProvider = FutureProvider.autoDispose<List<Plan>>((ref) => ref.read(subscriptionRepositoryProvider).plans());

final planDetailProvider = FutureProvider.autoDispose.family<Plan, String>((ref, id) => ref.read(subscriptionRepositoryProvider).plan(id));

/// The most recent subscription that is no longer active (to explain an expired plan).
final lastEndedSubscriptionProvider = FutureProvider.autoDispose<Subscription?>((ref) async {
  final history = await ref.read(subscriptionRepositoryProvider).history(pageSize: 5);
  for (final s in history.items) {
    if (s.status == 'EXPIRED') return s;
  }
  return null;
});

class SubscriptionHistoryController extends AsyncNotifier<Paged<Subscription>> {
  @override
  Future<Paged<Subscription>> build() async => Paged.first(await ref.read(subscriptionRepositoryProvider).history());

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(current.copyWith(loadingMore: true, clearError: true));
    try {
      state = AsyncData(current.append(await ref.read(subscriptionRepositoryProvider).history(page: current.page + 1)));
    } catch (error) {
      state = AsyncData(current.copyWith(loadingMore: false, moreError: error));
    }
  }
}

final subscriptionHistoryProvider = AsyncNotifierProvider.autoDispose<SubscriptionHistoryController, Paged<Subscription>>(SubscriptionHistoryController.new);

enum PaymentView { loading, pending, succeeded, failed, cancelled, error }

class PaymentStatusState {
  const PaymentStatusState({required this.view, this.payment, this.subscriptionActive = false, this.error, this.busy = false, this.checkoutFailed = false});
  final PaymentView view;
  final Payment? payment;

  /// True only once `/subscriptions/me` reports the subscription as active.
  final bool subscriptionActive;
  final Object? error;
  final bool busy;
  final bool checkoutFailed;

  PaymentStatusState copyWith({
    PaymentView? view,
    Payment? payment,
    bool? subscriptionActive,
    Object? error,
    bool clearError = false,
    bool? busy,
    bool? checkoutFailed,
  }) => PaymentStatusState(
    view: view ?? this.view,
    payment: payment ?? this.payment,
    subscriptionActive: subscriptionActive ?? this.subscriptionActive,
    error: clearError ? null : error ?? this.error,
    busy: busy ?? this.busy,
    checkoutFailed: checkoutFailed ?? this.checkoutFailed,
  );
}

/// Follows a payment until the provider's verified webhook settles it on the server. The app
/// never treats a client-side signal as success: the subscription is shown as active only after
/// `GET /subscriptions/me` says so.
class PaymentStatusController extends Notifier<PaymentStatusState> {
  PaymentStatusController(this.paymentId);
  final String paymentId;

  static const pollInterval = Duration(seconds: 3);

  /// Stop automatic polling after this many checks; the user can refresh manually.
  static const maxPolls = 60;
  Timer? _timer;
  int _polls = 0;

  @override
  PaymentStatusState build() {
    ref.onDispose(() => _timer?.cancel());
    unawaited(Future<void>.microtask(refresh));
    return const PaymentStatusState(view: PaymentView.loading);
  }

  Future<void> refresh() async {
    _timer?.cancel();
    try {
      final payment = await ref.read(subscriptionRepositoryProvider).payment(paymentId);
      await _apply(payment);
    } catch (error) {
      state = state.copyWith(view: state.payment == null ? PaymentView.error : state.view, error: error);
      _schedule();
    }
  }

  Future<void> _apply(Payment payment) async {
    switch (payment.status) {
      case 'SUCCEEDED':
      case 'PARTIALLY_REFUNDED':
        ref.invalidate(mySubscriptionsProvider);
        final mine = await ref.read(mySubscriptionsProvider.future);
        final active = mine.active != null && mine.active!.id == payment.subscriptionId;
        state = state.copyWith(view: PaymentView.succeeded, payment: payment, subscriptionActive: active, clearError: true);
        if (!active) _schedule();
      case 'FAILED':
        state = state.copyWith(view: PaymentView.failed, payment: payment, clearError: true);
        ref.invalidate(mySubscriptionsProvider);
      case 'CANCELLED':
      case 'REFUNDED':
        state = state.copyWith(view: PaymentView.cancelled, payment: payment, clearError: true);
        ref.invalidate(mySubscriptionsProvider);
      default:
        state = state.copyWith(view: PaymentView.pending, payment: payment, clearError: true);
        _schedule();
    }
  }

  void _schedule() {
    if (_polls >= maxPolls) return;
    _polls++;
    _timer = Timer(pollInterval, refresh);
  }

  Future<void> openCheckout() async {
    final payment = state.payment;
    if (payment == null) return;
    final result = await ref.read(paymentGatewayProvider).start(payment);
    state = state.copyWith(checkoutFailed: result == PaymentLaunch.failedToOpen);
  }

  Future<void> cancelPurchase() async {
    if (state.busy) return;
    state = state.copyWith(busy: true, clearError: true);
    try {
      await ref.read(subscriptionRepositoryProvider).cancelPending();
      _timer?.cancel();
      state = state.copyWith(busy: false);
      await refresh();
    } catch (error) {
      state = state.copyWith(busy: false, error: error);
    }
  }

  /// Development only: asks the API's sandbox gateway to deliver its signed webhook.
  Future<void> sandboxComplete({required bool succeed}) async {
    if (state.busy) return;
    state = state.copyWith(busy: true, clearError: true);
    try {
      await ref.read(subscriptionRepositoryProvider).completeSandboxPayment(paymentId, succeed: succeed);
      state = state.copyWith(busy: false);
      await refresh();
    } catch (error) {
      state = state.copyWith(busy: false, error: error);
    }
  }
}

final paymentStatusProvider = NotifierProvider.autoDispose.family<PaymentStatusController, PaymentStatusState, String>(PaymentStatusController.new);
