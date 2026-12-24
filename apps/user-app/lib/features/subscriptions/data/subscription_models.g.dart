// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Plan _$PlanFromJson(Map<String, dynamic> json) => _Plan(
  id: json['id'] as String,
  name: json['name'] as String,
  description: json['description'] as String?,
  price: json['price'] as String,
  currency: json['currency'] as String,
  durationMonths: (json['durationMonths'] as num).toInt(),
  totalLunchLimit: (json['totalLunchLimit'] as num?)?.toInt(),
  dailyLunchLimit: (json['dailyLunchLimit'] as num?)?.toInt(),
  monthlyLunchLimit: (json['monthlyLunchLimit'] as num?)?.toInt(),
  isActive: json['isActive'] as bool? ?? true,
  menuCount: (json['menuCount'] as num?)?.toInt(),
  menus: (json['menus'] as List<dynamic>?)?.map((e) => PlanMenu.fromJson(e as Map<String, dynamic>)).toList() ?? const <PlanMenu>[],
);

Map<String, dynamic> _$PlanToJson(_Plan instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'description': instance.description,
  'price': instance.price,
  'currency': instance.currency,
  'durationMonths': instance.durationMonths,
  'totalLunchLimit': instance.totalLunchLimit,
  'dailyLunchLimit': instance.dailyLunchLimit,
  'monthlyLunchLimit': instance.monthlyLunchLimit,
  'isActive': instance.isActive,
  'menuCount': instance.menuCount,
  'menus': instance.menus,
};

_PlanMenuRestaurant _$PlanMenuRestaurantFromJson(Map<String, dynamic> json) =>
    _PlanMenuRestaurant(id: json['id'] as String, name: json['name'] as String, logoUrl: json['logoUrl'] as String?);

Map<String, dynamic> _$PlanMenuRestaurantToJson(_PlanMenuRestaurant instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'logoUrl': instance.logoUrl,
};

_PlanMenuBranch _$PlanMenuBranchFromJson(Map<String, dynamic> json) => _PlanMenuBranch(
  id: json['id'] as String,
  name: json['name'] as String,
  city: json['city'] as String,
  restaurant: PlanMenuRestaurant.fromJson(json['restaurant'] as Map<String, dynamic>),
);

Map<String, dynamic> _$PlanMenuBranchToJson(_PlanMenuBranch instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'city': instance.city,
  'restaurant': instance.restaurant,
};

_PlanMenu _$PlanMenuFromJson(Map<String, dynamic> json) => _PlanMenu(
  id: json['id'] as String,
  name: json['name'] as String,
  description: json['description'] as String?,
  imageUrl: json['imageUrl'] as String?,
  regularPrice: json['regularPrice'] as String,
  currency: json['currency'] as String,
  branch: PlanMenuBranch.fromJson(json['branch'] as Map<String, dynamic>),
);

Map<String, dynamic> _$PlanMenuToJson(_PlanMenu instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'description': instance.description,
  'imageUrl': instance.imageUrl,
  'regularPrice': instance.regularPrice,
  'currency': instance.currency,
  'branch': instance.branch,
};

_Remaining _$RemainingFromJson(Map<String, dynamic> json) =>
    _Remaining(today: (json['today'] as num?)?.toInt(), thisMonth: (json['thisMonth'] as num?)?.toInt(), total: (json['total'] as num?)?.toInt());

Map<String, dynamic> _$RemainingToJson(_Remaining instance) => <String, dynamic>{
  'today': instance.today,
  'thisMonth': instance.thisMonth,
  'total': instance.total,
};

_Usage _$UsageFromJson(Map<String, dynamic> json) => _Usage(
  todayUtc: (json['todayUtc'] as num).toInt(),
  thisMonth: (json['thisMonth'] as num).toInt(),
  total: (json['total'] as num).toInt(),
  remaining: Remaining.fromJson(json['remaining'] as Map<String, dynamic>),
);

Map<String, dynamic> _$UsageToJson(_Usage instance) => <String, dynamic>{
  'todayUtc': instance.todayUtc,
  'thisMonth': instance.thisMonth,
  'total': instance.total,
  'remaining': instance.remaining,
};

_Payment _$PaymentFromJson(Map<String, dynamic> json) => _Payment(
  id: json['id'] as String,
  subscriptionId: json['subscriptionId'] as String?,
  provider: json['provider'] as String?,
  providerReference: json['providerReference'] as String?,
  status: json['status'] as String,
  amount: json['amount'] as String,
  currency: json['currency'] as String,
  refundedAmount: json['refundedAmount'] as String? ?? '0',
  checkoutUrl: json['checkoutUrl'] as String?,
  failureReason: json['failureReason'] as String?,
  paidAt: json['paidAt'] == null ? null : DateTime.parse(json['paidAt'] as String),
  createdAt: json['createdAt'] == null ? null : DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$PaymentToJson(_Payment instance) => <String, dynamic>{
  'id': instance.id,
  'subscriptionId': instance.subscriptionId,
  'provider': instance.provider,
  'providerReference': instance.providerReference,
  'status': instance.status,
  'amount': instance.amount,
  'currency': instance.currency,
  'refundedAmount': instance.refundedAmount,
  'checkoutUrl': instance.checkoutUrl,
  'failureReason': instance.failureReason,
  'paidAt': instance.paidAt?.toIso8601String(),
  'createdAt': instance.createdAt?.toIso8601String(),
};

_CompanyName _$CompanyNameFromJson(Map<String, dynamic> json) => _CompanyName(id: json['id'] as String, displayName: json['displayName'] as String);

Map<String, dynamic> _$CompanyNameToJson(_CompanyName instance) => <String, dynamic>{'id': instance.id, 'displayName': instance.displayName};

_Subscription _$SubscriptionFromJson(Map<String, dynamic> json) => _Subscription(
  id: json['id'] as String,
  planId: json['planId'] as String,
  planName: json['planName'] as String,
  status: json['status'] as String,
  allocationType: json['allocationType'] as String,
  durationMonths: (json['durationMonths'] as num).toInt(),
  dailyLunchLimit: (json['dailyLunchLimit'] as num?)?.toInt(),
  monthlyLunchLimit: (json['monthlyLunchLimit'] as num?)?.toInt(),
  totalLunchLimit: (json['totalLunchLimit'] as num?)?.toInt(),
  listPrice: json['listPrice'] as String,
  discountAmount: json['discountAmount'] as String,
  totalPrice: json['totalPrice'] as String,
  userContribution: json['userContribution'] as String,
  companyContribution: json['companyContribution'] as String,
  currency: json['currency'] as String,
  paymentStatus: json['paymentStatus'] as String,
  billingReference: json['billingReference'] as String?,
  startsAt: json['startsAt'] == null ? null : DateTime.parse(json['startsAt'] as String),
  endsAt: json['endsAt'] == null ? null : DateTime.parse(json['endsAt'] as String),
  createdAt: DateTime.parse(json['createdAt'] as String),
  cancellationReason: json['cancellationReason'] as String?,
  company: json['company'] == null ? null : CompanyName.fromJson(json['company'] as Map<String, dynamic>),
  usage: json['usage'] == null ? null : Usage.fromJson(json['usage'] as Map<String, dynamic>),
  payments: (json['payments'] as List<dynamic>?)?.map((e) => Payment.fromJson(e as Map<String, dynamic>)).toList() ?? const <Payment>[],
);

Map<String, dynamic> _$SubscriptionToJson(_Subscription instance) => <String, dynamic>{
  'id': instance.id,
  'planId': instance.planId,
  'planName': instance.planName,
  'status': instance.status,
  'allocationType': instance.allocationType,
  'durationMonths': instance.durationMonths,
  'dailyLunchLimit': instance.dailyLunchLimit,
  'monthlyLunchLimit': instance.monthlyLunchLimit,
  'totalLunchLimit': instance.totalLunchLimit,
  'listPrice': instance.listPrice,
  'discountAmount': instance.discountAmount,
  'totalPrice': instance.totalPrice,
  'userContribution': instance.userContribution,
  'companyContribution': instance.companyContribution,
  'currency': instance.currency,
  'paymentStatus': instance.paymentStatus,
  'billingReference': instance.billingReference,
  'startsAt': instance.startsAt?.toIso8601String(),
  'endsAt': instance.endsAt?.toIso8601String(),
  'createdAt': instance.createdAt.toIso8601String(),
  'cancellationReason': instance.cancellationReason,
  'company': instance.company,
  'usage': instance.usage,
  'payments': instance.payments,
};

_MySubscriptions _$MySubscriptionsFromJson(Map<String, dynamic> json) => _MySubscriptions(
  active: json['active'] == null ? null : Subscription.fromJson(json['active'] as Map<String, dynamic>),
  pending: json['pending'] == null ? null : Subscription.fromJson(json['pending'] as Map<String, dynamic>),
);

Map<String, dynamic> _$MySubscriptionsToJson(_MySubscriptions instance) => <String, dynamic>{'active': instance.active, 'pending': instance.pending};

_PromoValidation _$PromoValidationFromJson(Map<String, dynamic> json) => _PromoValidation(
  valid: json['valid'] as bool,
  code: json['code'] as String,
  reason: json['reason'] as String?,
  message: json['message'] as String?,
  listPrice: json['listPrice'] as String?,
  discountAmount: json['discountAmount'] as String?,
  totalPrice: json['totalPrice'] as String?,
  userContribution: json['userContribution'] as String?,
  companyContribution: json['companyContribution'] as String?,
  currency: json['currency'] as String?,
);

Map<String, dynamic> _$PromoValidationToJson(_PromoValidation instance) => <String, dynamic>{
  'valid': instance.valid,
  'code': instance.code,
  'reason': instance.reason,
  'message': instance.message,
  'listPrice': instance.listPrice,
  'discountAmount': instance.discountAmount,
  'totalPrice': instance.totalPrice,
  'userContribution': instance.userContribution,
  'companyContribution': instance.companyContribution,
  'currency': instance.currency,
};

_PurchaseResult _$PurchaseResultFromJson(Map<String, dynamic> json) => _PurchaseResult(
  subscription: Subscription.fromJson(json['subscription'] as Map<String, dynamic>),
  payment: json['payment'] == null ? null : Payment.fromJson(json['payment'] as Map<String, dynamic>),
  requiresPayment: json['requiresPayment'] as bool,
);

Map<String, dynamic> _$PurchaseResultToJson(_PurchaseResult instance) => <String, dynamic>{
  'subscription': instance.subscription,
  'payment': instance.payment,
  'requiresPayment': instance.requiresPayment,
};
