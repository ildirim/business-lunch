// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'qr_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_QrRef _$QrRefFromJson(Map<String, dynamic> json) => _QrRef(id: json['id'] as String, name: json['name'] as String);

Map<String, dynamic> _$QrRefToJson(_QrRef instance) => <String, dynamic>{'id': instance.id, 'name': instance.name};

_QrToken _$QrTokenFromJson(Map<String, dynamic> json) => _QrToken(
  tokenId: json['tokenId'] as String,
  qrPayload: json['qrPayload'] as String,
  expiresAt: DateTime.parse(json['expiresAt'] as String),
  ttlSeconds: (json['ttlSeconds'] as num).toInt(),
  branch: QrRef.fromJson(json['branch'] as Map<String, dynamic>),
  menu: QrRef.fromJson(json['menu'] as Map<String, dynamic>),
  distanceMeters: (json['distanceMeters'] as num).toDouble(),
  remaining: Remaining.fromJson(json['remaining'] as Map<String, dynamic>),
);

Map<String, dynamic> _$QrTokenToJson(_QrToken instance) => <String, dynamic>{
  'tokenId': instance.tokenId,
  'qrPayload': instance.qrPayload,
  'expiresAt': instance.expiresAt.toIso8601String(),
  'ttlSeconds': instance.ttlSeconds,
  'branch': instance.branch,
  'menu': instance.menu,
  'distanceMeters': instance.distanceMeters,
  'remaining': instance.remaining,
};

_QrStatus _$QrStatusFromJson(Map<String, dynamic> json) => _QrStatus(
  tokenId: json['tokenId'] as String,
  status: json['status'] as String,
  expiresAt: DateTime.parse(json['expiresAt'] as String),
  redemptionId: json['redemptionId'] as String?,
);

Map<String, dynamic> _$QrStatusToJson(_QrStatus instance) => <String, dynamic>{
  'tokenId': instance.tokenId,
  'status': instance.status,
  'expiresAt': instance.expiresAt.toIso8601String(),
  'redemptionId': instance.redemptionId,
};
