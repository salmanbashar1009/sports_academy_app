import 'package:json_annotation/json_annotation.dart';

part 'user_response_by_id.g.dart';

@JsonSerializable()
class UserResponseByID {
  final bool isPremium;
  final String coachPermissions;
  final String strengthCoachPermissions;
  final String statsPermissions;
  final String selectorPermissions;
  final String kitManPermissions;

  @JsonKey(name: '_id')
  final String id;
  final String email;
  final String password;
  final String signInMethod;
  final String firstName;
  final String? lastName;
  final String role;
  final List<dynamic> childOf;
  final List<dynamic> parentOf;
  final List<String> myCreatedTeams;
  final String sport;
  final String? teamName;
  final List<dynamic> fitnessTestResults;
  final List<dynamic> injuries;

  @JsonKey(name: 'createdAt')
  final DateTime createdAt;

  @JsonKey(name: 'updatedAt')
  final DateTime updatedAt;

  @JsonKey(name: '__v')
  final int? v;

  UserResponseByID({
    required this.isPremium,
    required this.coachPermissions,
    required this.strengthCoachPermissions,
    required this.statsPermissions,
    required this.selectorPermissions,
    required this.kitManPermissions,
    required this.id,
    required this.email,
    required this.password,
    required this.signInMethod,
    required this.firstName,
    this.lastName,
    required this.role,
    required this.childOf,
    required this.parentOf,
    required this.myCreatedTeams,
    required this.sport,
    this.teamName,
    required this.fitnessTestResults,
    required this.injuries,
    required this.createdAt,
    required this.updatedAt,
    this.v,
  });

  factory UserResponseByID.fromJson(Map<String, dynamic> json) =>
      _$UserResponseByIDFromJson(json);

  Map<String, dynamic> toJson() => _$UserResponseByIDToJson(this);

  // ADD THIS OVERRIDE
  @override
  String toString() {
    return 'UserResponseByID(\n'
        '  id: $id,\n'
        '  email: $email,\n'
        '  firstName: $firstName,\n'
        '  lastName: $lastName,\n'
        '  role: $role,\n'
        '  sport: $sport,\n'
        '  teamName: $teamName,\n'
        '  isPremium: $isPremium,\n'
        '  createdAt: $createdAt\n'
        ')';
  }
}