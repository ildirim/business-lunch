import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/presentation/auth_widgets.dart';
import '../application/subscription_providers.dart';
import '../data/subscription_models.dart';

/// Purchase confirmation with an optional promo code. The purchase is created on the server
/// (PENDING_PAYMENT) and only activated by the payment provider's verified confirmation.
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key, required this.planId});
  final String planId;

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _promo = TextEditingController();

  /// One key per checkout: a retry after a network failure returns the same purchase.
  late final String _idempotencyKey = _randomKey();
  PromoValidation? _applied;
  String? _promoError;
  bool _checkingPromo = false;
  bool _buying = false;
  String? _error;

  static String _randomKey() {
    final r = Random.secure();
    return List.generate(32, (_) => r.nextInt(16).toRadixString(16)).join();
  }

  @override
  void dispose() {
    _promo.dispose();
    super.dispose();
  }

  Future<void> _applyPromo() async {
    final code = _promo.text.trim().toUpperCase();
    if (code.isEmpty || _checkingPromo) return;
    setState(() {
      _checkingPromo = true;
      _promoError = null;
    });
    try {
      final result = await ref.read(subscriptionRepositoryProvider).validatePromo(code: code, planId: widget.planId);
      if (!mounted) return;
      setState(() {
        _applied = result.valid ? result : null;
        _promoError = result.valid ? null : promoMessage(context.l10n, result.reason ?? '');
      });
    } catch (error) {
      if (mounted) setState(() => _promoError = describeError(context.l10n, error).message);
    } finally {
      if (mounted) setState(() => _checkingPromo = false);
    }
  }

  void _clearPromo() => setState(() {
    _applied = null;
    _promoError = null;
    _promo.clear();
  });

  Future<void> _buy() async {
    if (_buying) return;
    setState(() {
      _buying = true;
      _error = null;
    });
    try {
      final result = await ref.read(subscriptionRepositoryProvider).purchase(planId: widget.planId, promoCode: _applied?.code, idempotencyKey: _idempotencyKey);
      ref.invalidate(mySubscriptionsProvider);
      if (!mounted) return;
      final payment = result.payment;
      if (result.requiresPayment && payment != null) {
        await ref.read(paymentGatewayProvider).start(payment);
        if (mounted) context.pushReplacement('/payments/${payment.id}');
      } else if (payment != null) {
        // Nothing left to pay (promo / company-paid): the server already decided; show its status.
        context.pushReplacement('/payments/${payment.id}');
      } else {
        context.go('/plans');
      }
    } catch (error) {
      if (mounted) setState(() => _error = describeError(context.l10n, error).message);
    } finally {
      if (mounted) setState(() => _buying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final plan = ref.watch(planDetailProvider(widget.planId));
    final pending = ref.watch(mySubscriptionsProvider).value?.pending;
    return Scaffold(
      appBar: AppBar(title: Text(l.checkoutTitle)),
      body: AsyncBody(
        value: plan,
        onRetry: () => ref.invalidate(planDetailProvider(widget.planId)),
        builder: (p) {
          final applied = _applied;
          final total = applied?.totalPrice ?? p.price;
          final userPays = applied?.userContribution;
          final companyPays = applied?.companyContribution;
          return FormPage(
            children: [
              Text(p.name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
              Text(l.plansDuration(p.durationMonths)),
              const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('checkout.promo'),
                      controller: _promo,
                      enabled: applied == null,
                      textCapitalization: TextCapitalization.characters,
                      decoration: InputDecoration(
                        labelText: '${l.checkoutPromoLabel} (${l.commonOptional})',
                        errorText: _promoError,
                        errorMaxLines: 2,
                        prefixIcon: const Icon(Icons.local_offer_outlined),
                      ),
                      onSubmitted: (_) => _applyPromo(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: applied == null
                        ? OutlinedButton(
                            key: const Key('checkout.applyPromo'),
                            onPressed: _checkingPromo ? null : _applyPromo,
                            child: _checkingPromo
                                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                                : Text(l.checkoutApplyPromo),
                          )
                        : IconButton(tooltip: l.commonReset, onPressed: _clearPromo, icon: const Icon(Icons.close)),
                  ),
                ],
              ),
              if (applied != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(l.checkoutPromoApplied, style: TextStyle(color: Theme.of(context).colorScheme.primary)),
                ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      InfoRow(label: l.checkoutListPrice, value: Fmt.money(p.price, p.currency)),
                      if (applied?.discountAmount != null && !Fmt.isZero(applied!.discountAmount!))
                        InfoRow(label: l.checkoutDiscount, value: '− ${Fmt.money(applied.discountAmount!, p.currency)}'),
                      const Divider(),
                      InfoRow(key: const Key('checkout.total'), label: l.checkoutTotal, value: Fmt.money(total, p.currency), emphasize: true),
                      if (companyPays != null && !Fmt.isZero(companyPays)) ...[
                        InfoRow(label: l.checkoutCompanyPays, value: Fmt.money(companyPays, p.currency)),
                        InfoRow(label: l.checkoutYouPay, value: Fmt.money(userPays ?? total, p.currency), emphasize: true),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(l.checkoutNote, style: Theme.of(context).textTheme.bodySmall),
              if (pending != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(l.checkoutReplacesPending, style: Theme.of(context).textTheme.bodySmall),
                ),
              const SizedBox(height: 20),
              FormErrorBanner(message: _error),
              BusyButton(key: const Key('checkout.confirm'), label: l.checkoutConfirm, busy: _buying, onPressed: _buy),
            ],
          );
        },
      ),
    );
  }
}
