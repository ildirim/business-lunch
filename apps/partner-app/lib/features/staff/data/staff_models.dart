import 'package:freezed_annotation/freezed_annotation.dart';

import '../../scanner/data/scan_models.dart';

part 'staff_models.freezed.dart';
part 'staff_models.g.dart';

@freezed
abstract class StaffMember with _$StaffMember {
  const factory StaffMember({
    required String id,
    required String fullName,
    required String phone,
    String? email,
    required String role,
    required String status,
    DateTime? lastLoginAt,
    required DateTime createdAt,
    @Default(<Ref>[]) List<Ref> branches,
  }) = _StaffMember;
  factory StaffMember.fromJson(Map<String, dynamic> json) => _$StaffMemberFromJson(json);
}
