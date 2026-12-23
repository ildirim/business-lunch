import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/session.dart';

class Subscription {
  const Subscription({
    required this.planName,
    required this.endsAt,
    required this.leftToday,
    required this.leftTotal,
  });

  factory Subscription.fromJson(Json json) {
    final total = json['maxLunchesTotal'] as int?;
    return Subscription(
      planName: (json['plan'] as Json)['name'] as String,
      endsAt: DateTime.parse(json['endsAt'] as String),
      leftToday: (json['maxLunchesDaily'] as int) - (json['redeemedToday'] as int),
      leftTotal: total == null ? null : total - (json['redeemedTotal'] as int),
    );
  }

  final String planName;
  final DateTime endsAt;
  final int leftToday;

  /// Null when the plan has no total cap.
  final int? leftTotal;
}

class LunchMenu {
  const LunchMenu({
    required this.id,
    required this.name,
    required this.items,
    required this.hours,
    required this.restaurant,
    required this.branch,
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  factory LunchMenu.fromJson(Json json) {
    final branch = json['branch'] as Json;
    return LunchMenu(
      id: json['id'] as String,
      name: json['name'] as String,
      items: [for (final item in json['items'] as List) (item as Json)['name'] as String],
      hours: '${json['availableFrom']}-${json['availableUntil']}',
      restaurant: (branch['restaurant'] as Json)['name'] as String,
      branch: branch['name'] as String,
      address: '${branch['address']}, ${branch['city']}',
      // Decimals travel as strings to keep their precision.
      latitude: double.parse(branch['latitude'] as String),
      longitude: double.parse(branch['longitude'] as String),
    );
  }

  final String id;
  final String name;
  final List<String> items;
  final String hours;
  final String restaurant;
  final String branch;
  final String address;
  final double latitude;
  final double longitude;
}

final subscriptionProvider = FutureProvider.autoDispose<Subscription?>((ref) async {
  ref.watch(accountIdProvider);
  final json = await ref.watch(apiClientProvider).get<Json?>('/user/subscription');
  return json == null ? null : Subscription.fromJson(json);
});

final menusProvider = FutureProvider.autoDispose<List<LunchMenu>>((ref) async {
  ref.watch(accountIdProvider);
  final rows = await ref.watch(apiClientProvider).get<List<dynamic>>('/user/menus');
  return [for (final row in rows) LunchMenu.fromJson(row as Json)];
});
