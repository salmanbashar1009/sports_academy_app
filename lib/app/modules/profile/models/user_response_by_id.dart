import 'package:json_annotation/json_annotation.dart';

// Hide the 'json' constant from dart:convert to avoid naming conflicts
// (prevents errors like "JsonCodec can't be assigned to Location")

part 'user_response_by_id.g.dart';

@JsonSerializable()
class UserResponseByID {
  final bool isPremium;

  // These are often "000000000" or null → make nullable
  final String? coachPermissions;
  final String? strengthCoachPermissions;
  final String? statsPermissions;
  final String? selectorPermissions;
  final String? kitManPermissions;

  @JsonKey(name: '_id')
  final String id;
  final String email;

  // Password should NEVER be returned in getUser → MUST be nullable
  final String? password;

  final String signInMethod;
  final String firstName;
  final String? lastName;
  final String role;
  final List<dynamic>? childOf;
  final List<dynamic>? parentOf;
  final List<String>? myCreatedTeams;
  final String sport;
  final String? teamName;
  final List<dynamic>? fitnessTestResults;
  final List<dynamic>? injuries;
  final Map<String, dynamic>? team;

  @JsonKey(name: 'createdAt')
  final DateTime? createdAt; // Also make these nullable if API might omit

  @JsonKey(name: 'updatedAt')
  final DateTime? updatedAt;

  @JsonKey(name: '__v')
  final int? v;

  // Optional fields
  final String? imageUrl;
  final Map<String, dynamic>? phone;
  final String? position;
  final String? location;
  final String? parentInvitationToken;
  final String? teamId;

  UserResponseByID({
    required this.isPremium,
    this.coachPermissions,
    this.strengthCoachPermissions,
    this.statsPermissions,
    this.selectorPermissions,
    this.kitManPermissions,
    required this.id,
    required this.email,
    this.password,
    required this.signInMethod,
    required this.firstName,
    this.lastName,
    required this.role,
    this.childOf,
    this.parentOf,
    this.myCreatedTeams,
    required this.sport,
    this.teamName,
    this.fitnessTestResults,
    this.injuries,
    this.team,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.imageUrl,
    this.phone,
    this.position,
    this.location,
    this.parentInvitationToken,
    this.teamId,
  });

  factory UserResponseByID.fromJson(Map<String, dynamic> json) =>
      _$UserResponseByIDFromJson(json);

  Map<String, dynamic> toJson() => _$UserResponseByIDToJson(this);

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
        '  position: $position,\n'
        '  phone: $phone,\n'
        '  imageUrl: $imageUrl,\n'
        '  location: $location,\n'
        '  isPremium: $isPremium,\n'
        '  createdAt: $createdAt,\n'
        '  updatedAt: $updatedAt\n'
        ')';
  }
}
