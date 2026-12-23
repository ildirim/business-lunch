import 'api_client.dart';

class Profile {
  const Profile({
    required this.id,
    required this.fullName,
    required this.restaurant,
    required this.branch,
    required this.permissions,
  });

  factory Profile.fromJson(Json json) => Profile(
    id: json['id'] as String,
    fullName: json['fullName'] as String,
    restaurant: (json['restaurant'] as Json)['name'] as String,
    branch: (json['branch'] as Json?)?['name'] as String?,
    permissions: {...(json['permissions'] as List).cast<String>()},
  );

  final String id;
  final String fullName;
  final String restaurant;

  /// Null for a manager who covers every branch.
  final String? branch;
  final Set<String> permissions;

  bool get canSeePayouts => permissions.contains('payouts:read');
}
