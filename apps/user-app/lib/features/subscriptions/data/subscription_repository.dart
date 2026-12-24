import '../../../core/models/page.dart';
import '../../../core/network/api_client.dart';
import 'subscription_models.dart';

class SubscriptionRepository {
  SubscriptionRepository(this._api);
  final ApiClient _api;

  /// Plans on sale; with [menuId], only those that include the menu (upgrade options).
  Future<List<Plan>> plans({String? menuId}) =>
      _api.get('/subscriptions/plans', query: {'menuId': menuId}, decode: (j) => asList(j).map(Plan.fromJson).toList());

  Future<Plan> plan(String id) => _api.get('/subscriptions/plans/$id', decode: (j) => Plan.fromJson(asMap(j)));

  Future<MySubscriptions> mine() => _api.get('/subscriptions/me', decode: (j) => MySubscriptions.fromJson(asMap(j)));

  Future<PageResult<Subscription>> history({int page = 1, int pageSize = 20}) =>
      _api.get('/subscriptions/history', query: {'page': page, 'pageSize': pageSize}, decode: (j) => PageResult.fromJson(asMap(j), Subscription.fromJson));

  Future<PromoValidation> validatePromo({required String code, required String planId}) =>
      _api.post('/subscriptions/validate-promo-code', body: {'code': code, 'planId': planId}, decode: (j) => PromoValidation.fromJson(asMap(j)));

  /// [idempotencyKey] makes retries after a network failure return the same purchase.
  Future<PurchaseResult> purchase({required String planId, String? promoCode, required String idempotencyKey}) => _api.post(
    '/subscriptions/purchase',
    body: {'planId': planId, 'promoCode': ?promoCode},
    headers: {'Idempotency-Key': idempotencyKey},
    decode: (j) => PurchaseResult.fromJson(asMap(j)),
  );

  Future<PurchaseResult> cancelPending() => _api.post('/subscriptions/me/pending/cancel', decode: (j) => PurchaseResult.fromJson(asMap(j)));

  Future<Payment> payment(String id) => _api.get('/payments/$id', decode: (j) => Payment.fromJson(asMap(j)));

  /// Development only (sandbox provider, non-production API): asks the sandbox gateway to send
  /// its signed webhook. The API answers 404 in production.
  Future<Payment> completeSandboxPayment(String id, {required bool succeed}) =>
      _api.post('/payments/$id/sandbox/complete', body: {'outcome': succeed ? 'succeeded' : 'failed'}, decode: (j) => Payment.fromJson(asMap(j)));
}
