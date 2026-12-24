import 'package:geolocator/geolocator.dart';

/// A location fix as sent to the backend for geofence verification.
class LocationFix {
  const LocationFix({required this.latitude, required this.longitude, required this.accuracyMeters, required this.capturedAt, required this.isMocked});

  final double latitude;
  final double longitude;
  final double accuracyMeters;
  final DateTime capturedAt;
  final bool isMocked;

  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
    'accuracyMeters': accuracyMeters,
    'capturedAt': capturedAt.toUtc().toIso8601String(),
    'isMocked': isMocked,
  };
}

enum LocationFailureKind { serviceDisabled, permissionDenied, permissionDeniedForever, unavailable, accuracyTooLow }

class LocationFailure implements Exception {
  const LocationFailure(this.kind);
  final LocationFailureKind kind;

  @override
  String toString() => 'LocationFailure($kind)';
}

/// Location access for the app. The backend verifies distance, accuracy and freshness itself;
/// the checks here only give the user fast, specific feedback.
abstract interface class LocationService {
  /// A fresh, precise fix for QR generation. Throws [LocationFailure].
  Future<LocationFix> preciseFix();

  /// A best-effort position for sorting nearby restaurants (null when not available).
  Future<LocationFix?> approximateFix();

  Future<void> openAppSettings();
  Future<void> openLocationSettings();
}

class GeolocatorLocationService implements LocationService {
  const GeolocatorLocationService({this.maxAccuracyMeters = 100, this.timeout = const Duration(seconds: 15)});

  /// Mirrors the server's GEO_MAX_ACCURACY_METERS default.
  final double maxAccuracyMeters;
  final Duration timeout;

  Future<void> _ensurePermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) throw const LocationFailure(LocationFailureKind.serviceDisabled);
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.deniedForever) throw const LocationFailure(LocationFailureKind.permissionDeniedForever);
    if (permission == LocationPermission.denied || permission == LocationPermission.unableToDetermine) {
      throw const LocationFailure(LocationFailureKind.permissionDenied);
    }
  }

  @override
  Future<LocationFix> preciseFix() async {
    await _ensurePermission();
    final Position position;
    try {
      position = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(accuracy: LocationAccuracy.best, timeLimit: timeout),
      );
    } catch (_) {
      throw const LocationFailure(LocationFailureKind.unavailable);
    }
    if (position.accuracy <= 0 || position.accuracy > maxAccuracyMeters) throw const LocationFailure(LocationFailureKind.accuracyTooLow);
    return _toFix(position);
  }

  @override
  Future<LocationFix?> approximateFix() async {
    try {
      await _ensurePermission();
      final last = await Geolocator.getLastKnownPosition();
      if (last != null && DateTime.now().difference(last.timestamp) < const Duration(minutes: 10)) return _toFix(last);
      return _toFix(
        await Geolocator.getCurrentPosition(
          locationSettings: LocationSettings(accuracy: LocationAccuracy.medium, timeLimit: timeout),
        ),
      );
    } catch (_) {
      return null;
    }
  }

  LocationFix _toFix(Position p) =>
      LocationFix(latitude: p.latitude, longitude: p.longitude, accuracyMeters: p.accuracy, capturedAt: p.timestamp, isMocked: p.isMocked);

  @override
  Future<void> openAppSettings() => Geolocator.openAppSettings();

  @override
  Future<void> openLocationSettings() => Geolocator.openLocationSettings();
}
