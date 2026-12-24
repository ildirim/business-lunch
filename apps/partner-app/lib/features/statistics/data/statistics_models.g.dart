// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'statistics_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Payable _$PayableFromJson(Map<String, dynamic> json) =>
    _Payable(currency: json['currency'] as String, count: (json['count'] as num).toInt(), payoutAmount: json['payoutAmount'] as String);

Map<String, dynamic> _$PayableToJson(_Payable instance) => <String, dynamic>{
  'currency': instance.currency,
  'count': instance.count,
  'payoutAmount': instance.payoutAmount,
};

_Totals _$TotalsFromJson(Map<String, dynamic> json) => _Totals(
  completed: (json['completed'] as num).toInt(),
  cancelled: (json['cancelled'] as num).toInt(),
  payableByCurrency: (json['payableByCurrency'] as List<dynamic>?)?.map((e) => Payable.fromJson(e as Map<String, dynamic>)).toList() ?? const <Payable>[],
);

Map<String, dynamic> _$TotalsToJson(_Totals instance) => <String, dynamic>{
  'completed': instance.completed,
  'cancelled': instance.cancelled,
  'payableByCurrency': instance.payableByCurrency,
};

_DayCount _$DayCountFromJson(Map<String, dynamic> json) => _DayCount(date: json['date'] as String, count: (json['count'] as num).toInt());

Map<String, dynamic> _$DayCountToJson(_DayCount instance) => <String, dynamic>{'date': instance.date, 'count': instance.count};

_MenuCount _$MenuCountFromJson(Map<String, dynamic> json) =>
    _MenuCount(lunchMenuId: json['lunchMenuId'] as String, name: json['name'] as String, count: (json['count'] as num).toInt());

Map<String, dynamic> _$MenuCountToJson(_MenuCount instance) => <String, dynamic>{
  'lunchMenuId': instance.lunchMenuId,
  'name': instance.name,
  'count': instance.count,
};

_RedemptionStatistics _$RedemptionStatisticsFromJson(Map<String, dynamic> json) => _RedemptionStatistics(
  totals: Totals.fromJson(json['totals'] as Map<String, dynamic>),
  byDay: (json['byDay'] as List<dynamic>?)?.map((e) => DayCount.fromJson(e as Map<String, dynamic>)).toList() ?? const <DayCount>[],
  topMenus: (json['topMenus'] as List<dynamic>?)?.map((e) => MenuCount.fromJson(e as Map<String, dynamic>)).toList() ?? const <MenuCount>[],
);

Map<String, dynamic> _$RedemptionStatisticsToJson(_RedemptionStatistics instance) => <String, dynamic>{
  'totals': instance.totals,
  'byDay': instance.byDay,
  'topMenus': instance.topMenus,
};

_ScanCounts _$ScanCountsFromJson(Map<String, dynamic> json) => _ScanCounts(
  verified: (json['verified'] as num).toInt(),
  rejected: (json['rejected'] as num).toInt(),
  confirmed: (json['confirmed'] as num).toInt(),
  confirmRejected: (json['confirmRejected'] as num).toInt(),
);

Map<String, dynamic> _$ScanCountsToJson(_ScanCounts instance) => <String, dynamic>{
  'verified': instance.verified,
  'rejected': instance.rejected,
  'confirmed': instance.confirmed,
  'confirmRejected': instance.confirmRejected,
};

_CodeCount _$CodeCountFromJson(Map<String, dynamic> json) => _CodeCount(code: json['code'] as String, count: (json['count'] as num).toInt());

Map<String, dynamic> _$CodeCountToJson(_CodeCount instance) => <String, dynamic>{'code': instance.code, 'count': instance.count};

_ScanActivity _$ScanActivityFromJson(Map<String, dynamic> json) => _ScanActivity(
  scans: ScanCounts.fromJson(json['scans'] as Map<String, dynamic>),
  failedByCode: (json['failedByCode'] as List<dynamic>?)?.map((e) => CodeCount.fromJson(e as Map<String, dynamic>)).toList() ?? const <CodeCount>[],
  pendingConfirmations: (json['pendingConfirmations'] as num).toInt(),
);

Map<String, dynamic> _$ScanActivityToJson(_ScanActivity instance) => <String, dynamic>{
  'scans': instance.scans,
  'failedByCode': instance.failedByCode,
  'pendingConfirmations': instance.pendingConfirmations,
};
