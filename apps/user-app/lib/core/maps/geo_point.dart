/// Provider-neutral coordinate, so features never depend on a specific map SDK.
class GeoPoint {
  const GeoPoint(this.latitude, this.longitude) : assert(latitude >= -90 && latitude <= 90), assert(longitude >= -180 && longitude <= 180);

  final double latitude;
  final double longitude;

  @override
  bool operator ==(Object other) => other is GeoPoint && other.latitude == latitude && other.longitude == longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);
}

class MapMarker {
  const MapMarker({required this.id, required this.position, required this.title, this.subtitle});

  final String id;
  final GeoPoint position;
  final String title;
  final String? subtitle;
}
