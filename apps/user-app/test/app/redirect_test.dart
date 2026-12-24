import 'package:business_lunch_user/app/router.dart';
import 'package:business_lunch_user/core/maps/geo_point.dart';
import 'package:business_lunch_user/features/auth/application/session_controller.dart';
import 'package:business_lunch_user/features/discovery/application/discovery_providers.dart';
import 'package:business_lunch_user/features/discovery/data/discovery_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('redirectFor', () {
    String? r(SessionStatus s, bool? onboarding, String at) => redirectFor(status: s, onboardingDone: onboarding, location: at);

    test('waits on the splash screen while restoring', () {
      expect(r(SessionStatus.unknown, true, '/home'), '/splash');
      expect(r(SessionStatus.signedOut, null, '/login'), '/splash');
      expect(r(SessionStatus.unknown, true, '/splash'), isNull);
    });

    test('first launch shows onboarding, then sign-in', () {
      expect(r(SessionStatus.signedOut, false, '/splash'), '/onboarding');
      expect(r(SessionStatus.signedOut, true, '/onboarding'), '/login');
      expect(r(SessionStatus.signedOut, true, '/home'), '/login');
      expect(r(SessionStatus.signedOut, true, '/register'), isNull);
      expect(r(SessionStatus.signedOut, false, '/register'), isNull);
    });

    test('a signed-in user must bind the device first', () {
      expect(r(SessionStatus.deviceRequired, true, '/home'), '/device');
      expect(r(SessionStatus.deviceRequired, true, '/qr'), '/device');
      expect(r(SessionStatus.deviceRequired, true, '/device'), isNull);
    });

    test('a ready user leaves auth screens for home', () {
      for (final at in ['/splash', '/login', '/register', '/device', '/onboarding']) {
        expect(r(SessionStatus.ready, true, at), '/home', reason: at);
      }
      expect(r(SessionStatus.ready, true, '/plans/p1'), isNull);
    });
  });

  group('discovery query', () {
    const origin = GeoPoint(40.4, 49.8);

    test('near me sends the origin and radius, sorted by distance', () {
      final q = const DiscoveryFilters(radiusKm: 3).toQuery(origin).toQuery();
      expect(q['latitude'], 40.4);
      expect(q['radiusKm'], 3);
      expect(q['sortBy'], 'distance');
      expect(q.containsKey('minLatitude'), isFalse);
    });

    test('without a position falls back to name order', () {
      final q = const DiscoveryFilters().toQuery(null).toQuery();
      expect(q.containsKey('latitude'), isFalse);
      expect(q['sortBy'], 'name');
    });

    test('a selected map area sends bounds instead of a radius', () {
      final q = const DiscoveryFilters(area: DiscoveryArea.mapArea, bounds: (GeoPoint(40.3, 49.7), GeoPoint(40.5, 50.0))).toQuery(origin).toQuery();
      expect(q['minLatitude'], 40.3);
      expect(q['maxLongitude'], 50.0);
      expect(q.containsKey('radiusKm'), isFalse);
    });

    test('plan and availability filters', () {
      final q = const DiscoveryFilters(eligibleOnly: true, availableNow: true, search: ' green ', sort: RestaurantSort.name).toQuery(origin).toQuery();
      expect(q['eligibleOnly'], true);
      expect(q['availableNow'], true);
      expect(q['search'], 'green');
      expect(q['sortBy'], 'name');
    });
  });
}
