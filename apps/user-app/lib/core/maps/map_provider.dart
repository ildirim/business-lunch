import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'geo_point.dart';
import 'google_map_provider.dart';

/// Visible map area: south-west and north-east corners.
typedef GeoBounds = (GeoPoint southWest, GeoPoint northEast);

/// Abstraction over the map SDK. Features render maps through this interface only, so the
/// provider (Google Maps today) can be replaced, e.g. by a regional provider, without touching them.
abstract interface class MapProvider {
  Widget buildMap({
    required GeoPoint initialCenter,
    double initialZoom,
    List<MapMarker> markers,
    void Function(MapMarker marker)? onMarkerTap,
    void Function(GeoBounds bounds)? onCameraIdle,
    bool showMyLocation,
  });
}

final mapProviderProvider = Provider<MapProvider>((ref) => const GoogleMapProvider());
