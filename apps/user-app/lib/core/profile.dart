import 'api_client.dart';

class Profile {
  const Profile({required this.id, required this.fullName, required this.email});

  factory Profile.fromJson(Json json) => Profile(
    id: json['id'] as String,
    fullName: json['fullName'] as String,
    email: json['email'] as String,
  );

  final String id;
  final String fullName;
  final String email;
}
