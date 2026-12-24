import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:material_ui/material_ui.dart';

import 'geo_point.dart';
import 'map_provider.dart';

/// Google Maps implementation. Requires `MAPS_API_KEY` to be configured for the native
/// projects (see README: Android `local.properties`, iOS `ios/Flutter/Secrets.xcconfig`).
class GoogleMapProvider implements MapProvider {
  const GoogleMapProvider();

  @override
  Widget buildMap({
    required GeoPoint initialCenter,
    double initialZoom = 14,
    List<MapMarker> markers = const [],
    void Function(MapMarker marker)? onMarkerTap,
    void Function(GeoBounds bounds)? onCameraIdle,
    bool showMyLocation = false,
  }) => _GoogleMapView(
    center: initialCenter,
    zoom: initialZoom,
    markers: markers,
    onMarkerTap: onMarkerTap,
    onCameraIdle: onCameraIdle,
    showMyLocation: showMyLocation,
  );
}

class _GoogleMapView extends StatefulWidget {
  const _GoogleMapView({required this.center, required this.zoom, required this.markers, this.onMarkerTap, this.onCameraIdle, required this.showMyLocation});
  final GeoPoint center;
  final double zoom;
  final List<MapMarker> markers;
  final void Function(MapMarker marker)? onMarkerTap;
  final void Function(GeoBounds bounds)? onCameraIdle;
  final bool showMyLocation;

  @override
  State<_GoogleMapView> createState() => _GoogleMapViewState();
}

class _GoogleMapViewState extends State<_GoogleMapView> {
  gmaps.GoogleMapController? _controller;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _idle() async {
    final controller = _controller;
    final callback = widget.onCameraIdle;
    if (controller == null || callback == null) return;
    final region = await controller.getVisibleRegion();
    callback((GeoPoint(region.southwest.latitude, region.southwest.longitude), GeoPoint(region.northeast.latitude, region.northeast.longitude)));
  }

  @override
  Widget build(BuildContext context) => gmaps.GoogleMap(
    initialCameraPosition: gmaps.CameraPosition(target: gmaps.LatLng(widget.center.latitude, widget.center.longitude), zoom: widget.zoom),
    myLocationEnabled: widget.showMyLocation,
    myLocationButtonEnabled: widget.showMyLocation,
    onMapCreated: (controller) => _controller = controller,
    onCameraIdle: _idle,
    markers: {
      for (final marker in widget.markers)
        gmaps.Marker(
          markerId: gmaps.MarkerId(marker.id),
          position: gmaps.LatLng(marker.position.latitude, marker.position.longitude),
          infoWindow: gmaps.InfoWindow(
            title: marker.title,
            snippet: marker.subtitle,
            onTap: widget.onMarkerTap == null ? null : () => widget.onMarkerTap!(marker),
          ),
        ),
    },
  );
}
