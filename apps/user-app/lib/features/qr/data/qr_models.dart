import 'package:freezed_annotation/freezed_annotation.dart';

import '../../subscriptions/data/subscription_models.dart';

part 'qr_models.freezed.dart';
part 'qr_models.g.dart';

@freezed
abstract class QrRef with _$QrRef {
  const factory QrRef({required String id, required String name}) = _QrRef;
  factory QrRef.fromJson(Map<String, dynamic> json) => _$QrRefFromJson(json);
}

/// A server-issued redemption code. `qrPayload` is the opaque signed token shown as the QR image.
@freezed
abstract class QrToken with _$QrToken {
  const factory QrToken({
    required String tokenId,
    required String qrPayload,
    required DateTime expiresAt,
    required int ttlSeconds,
    required QrRef branch,
    required QrRef menu,
    required double distanceMeters,
    required Remaining remaining,
  }) = _QrToken;
  factory QrToken.fromJson(Map<String, dynamic> json) => _$QrTokenFromJson(json);
}

@freezed
abstract class QrStatus with _$QrStatus {
  const factory QrStatus({required String tokenId, required String status, required DateTime expiresAt, String? redemptionId}) = _QrStatus;
  factory QrStatus.fromJson(Map<String, dynamic> json) => _$QrStatusFromJson(json);
}
