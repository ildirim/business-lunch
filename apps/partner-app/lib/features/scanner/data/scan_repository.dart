import '../../../core/location/location_service.dart';
import '../../../core/network/api_client.dart';
import 'scan_models.dart';

/// Two-step redemption. The server validates everything; the app only relays the scanned text.
class ScanRepository {
  ScanRepository(this._api);
  final ApiClient _api;

  /// Step 1: the server validates the code (signature, 30 s expiry, single use, subscription,
  /// plan, branch, staff, geofence, limits, availability) and holds it for confirmation.
  Future<ScanVerification> scan({required String qrPayload, required String branchId, required LocationFix scannerLocation}) => _api.post(
    '/partner/qr/scan',
    body: {'qrPayload': qrPayload, 'branchId': branchId, 'scannerLocation': scannerLocation.toJson()},
    decode: (j) => ScanVerification.fromJson(asMap(j)),
  );

  /// Step 2: the server redeems atomically. Safe to retry with the same [verificationId].
  Future<Confirmation> confirm(String verificationId) =>
      _api.post('/partner/qr/confirm', body: {'verificationId': verificationId}, decode: (j) => Confirmation.fromJson(asMap(j)));
}
