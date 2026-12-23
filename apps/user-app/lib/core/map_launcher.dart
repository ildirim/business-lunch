import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// Shows a place on a map. Swap the implementation to embed a map SDK later.
abstract interface class MapLauncher {
  /// Returns false when no app could open the map.
  Future<bool> show({required double latitude, required double longitude});
}

/// Opens the phone's map app, or the browser. Needs no API key.
class ExternalMapLauncher implements MapLauncher {
  @override
  Future<bool> show({required double latitude, required double longitude}) async {
    final query = {'api': '1', 'query': '$latitude,$longitude'};
    try {
      return await launchUrl(
        Uri.https('www.google.com', '/maps/search/', query),
        mode: LaunchMode.externalApplication,
      );
    } on PlatformException {
      return false;
    }
  }
}

final mapLauncherProvider = Provider<MapLauncher>((ref) => ExternalMapLauncher());
