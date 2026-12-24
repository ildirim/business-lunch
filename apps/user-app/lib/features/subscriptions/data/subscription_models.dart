import 'package:freezed_annotation/freezed_annotation.dart';

part 'subscription_models.freezed.dart';
part 'subscription_models.g.dart';

@freezed
abstract class Plan with _$Plan {
  const factory Plan({
    required String id,
    required String name,
    String? description,
    required String price,
    required String currency,
    required int durationMonths,
    int? totalLunchLimit,
    int? dailyLunchLimit,
    int? monthlyLunchLimit,
    @Default(true) bool isActive,
    int? menuCount,
    @Default(<PlanMenu>[]) List<PlanMenu> menus,
  }) = _Plan;
  factory Plan.fromJson(Map<String, dynamic> json) => _$PlanFromJson(json);
}

@freezed
abstract class PlanMenuRestaurant with _$PlanMenuRestaurant {
  const factory PlanMenuRestaurant({required String id, required String name, String? logoUrl}) = _PlanMenuRestaurant;
  factory PlanMenuRestaurant.fromJson(Map<String, dynamic> json) => _$PlanMenuRestaurantFromJson(json);
}

@freezed
abstract class PlanMenuBranch with _$PlanMenuBranch {
  const factory PlanMenuBranch({required String id, required String name, required String city, required PlanMenuRestaurant restaurant}) = _PlanMenuBranch;
  factory PlanMenuBranch.fromJson(Map<String, dynamic> json) => _$PlanMenuBranchFromJson(json);
}

@freezed
abstract class PlanMenu with _$PlanMenu {
  const factory PlanMenu({
    required String id,
    required String name,
    String? description,
    String? imageUrl,
    required String regularPrice,
    required String currency,
    required PlanMenuBranch branch,
  }) = _PlanMenu;
  factory PlanMenu.fromJson(Map<String, dynamic> json) => _$PlanMenuFromJson(json);
}

@freezed
abstract class Remaining with _$Remaining {
  const factory Remaining({int? today, int? thisMonth, int? total}) = _Remaining;
  factory Remaining.fromJson(Map<String, dynamic> json) => _$RemainingFromJson(json);
}

@freezed
abstract class Usage with _$Usage {
  const factory Usage({required int todayUtc, required int thisMonth, required int total, required Remaining remaining}) = _Usage;
  factory Usage.fromJson(Map<String, dynamic> json) => _$UsageFromJson(json);
}

@freezed
abstract class Payment with _$Payment {
  const Payment._();
  const factory Payment({
    required String id,
    String? subscriptionId,
    String? provider,
    String? providerReference,
    required String status,
    required String amount,
    required String currency,
    @Default('0') String refundedAmount,
    String? checkoutUrl,
    String? failureReason,
    DateTime? paidAt,
    DateTime? createdAt,
  }) = _Payment;
  factory Payment.fromJson(Map<String, dynamic> json) => _$PaymentFromJson(json);

  bool get isPending => status == 'PENDING';
  bool get isFinal => !isPending;
}

@freezed
abstract class CompanyName with _$CompanyName {
  const factory CompanyName({required String id, required String displayName}) = _CompanyName;
  factory CompanyName.fromJson(Map<String, dynamic> json) => _$CompanyNameFromJson(json);
}

@freezed
abstract class Subscription with _$Subscription {
  const factory Subscription({
    required String id,
    required String planId,
    required String planName,
    required String status,
    required String allocationType,
    required int durationMonths,
    int? dailyLunchLimit,
    int? monthlyLunchLimit,
    int? totalLunchLimit,
    required String listPrice,
    required String discountAmount,
    required String totalPrice,
    required String userContribution,
    required String companyContribution,
    required String currency,
    required String paymentStatus,
    String? billingReference,
    DateTime? startsAt,
    DateTime? endsAt,
    required DateTime createdAt,
    String? cancellationReason,
    CompanyName? company,
    Usage? usage,
    @Default(<Payment>[]) List<Payment> payments,
  }) = _Subscription;
  factory Subscription.fromJson(Map<String, dynamic> json) => _$SubscriptionFromJson(json);
}

@freezed
abstract class MySubscriptions with _$MySubscriptions {
  const factory MySubscriptions({Subscription? active, Subscription? pending}) = _MySubscriptions;
  factory MySubscriptions.fromJson(Map<String, dynamic> json) => _$MySubscriptionsFromJson(json);
}

@freezed
abstract class PromoValidation with _$PromoValidation {
  const factory PromoValidation({
    required bool valid,
    required String code,
    String? reason,
    String? message,
    String? listPrice,
    String? discountAmount,
    String? totalPrice,
    String? userContribution,
    String? companyContribution,
    String? currency,
  }) = _PromoValidation;
  factory PromoValidation.fromJson(Map<String, dynamic> json) => _$PromoValidationFromJson(json);
}

@freezed
abstract class PurchaseResult with _$PurchaseResult {
  const factory PurchaseResult({required Subscription subscription, Payment? payment, required bool requiresPayment}) = _PurchaseResult;
  factory PurchaseResult.fromJson(Map<String, dynamic> json) => _$PurchaseResultFromJson(json);
}
