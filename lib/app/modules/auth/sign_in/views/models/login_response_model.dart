import 'package:json_annotation/json_annotation.dart';

part 'login_response_model.g.dart';

@JsonSerializable()
class LoginResponse {
  final bool success;
  final String message;
  final LoginData data;

  LoginResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) =>
      _$LoginResponseFromJson(json);

  Map<String, dynamic> toJson() => _$LoginResponseToJson(this);

  @override
  String toString() =>
      'LoginResponse(success: $success, message: $message, data: $data)';
}

@JsonSerializable()
class LoginData {
  final String accessToken;
  final String refreshToken;
  final User user;

  LoginData({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });

  factory LoginData.fromJson(Map<String, dynamic> json) =>
      _$LoginDataFromJson(json);

  Map<String, dynamic> toJson() => _$LoginDataToJson(this);

  @override
  String toString() =>
      'LoginData(accessToken: $accessToken, refreshToken: $refreshToken, user: $user)';
}

@JsonSerializable()
class User {
  @JsonKey(name: '_id')
  final String id;
  final String email;
  final String signInMethod;
  final String imageUrl;
  final String firstName;
  final String lastName;
  final String? dateOfBirth;
  final String? gender;
  final String phone;
  final Location location;
  final String? otp;
  final String? otpExpiresIn;
  final String role;
  final String? coachPermissions;
  final String? coachInvitationToken;
  final String? strengthCoachPermissions;
  final String? strengthCoachInvitationToken;
  final String? statsPermissions;
  final String? statsInvitationToken;
  final String? selectorPermissions;
  final String? selectorInvitationToken;
  final String? kitManPermissions;
  final String? kitManInvitationToken;
  final String? teamId;
  final List<dynamic> childOf;
  final String? playerInvitationToken;
  final String position;
  final String? matchAttendance;
  final String? trainingAttendance;
  final String? gymAttendance;
  final String? recoveryAttendance;
  final String? personalSessions;
  final List<dynamic> fitnessTestResults;
  final List<dynamic> injuries;
  final String? parentInvitationToken;
  final List<dynamic> parentOf;
  final List<String> myCreatedTeams;
  final String sport;
  final String teamName;
  final String? stripeCustomerId;
  final bool? isPremium;
  final String? premiumExpiresAt;
  final String createdAt;
  final String updatedAt;

  User({
    required this.id,
    required this.email,
    required this.signInMethod,
    required this.imageUrl,
    required this.firstName,
    required this.lastName,
    this.dateOfBirth,
    this.gender,
    required this.phone,
    required this.location,
    this.otp,
    this.otpExpiresIn,
    required this.role,
    this.coachPermissions,
    this.coachInvitationToken,
    this.strengthCoachPermissions,
    this.strengthCoachInvitationToken,
    this.statsPermissions,
    this.statsInvitationToken,
    this.selectorPermissions,
    this.selectorInvitationToken,
    this.kitManPermissions,
    this.kitManInvitationToken,
    this.teamId,
    required this.childOf,
    this.playerInvitationToken,
    required this.position,
    this.matchAttendance,
    this.trainingAttendance,
    this.gymAttendance,
    this.recoveryAttendance,
    this.personalSessions,
    required this.fitnessTestResults,
    required this.injuries,
    this.parentInvitationToken,
    required this.parentOf,
    required this.myCreatedTeams,
    required this.sport,
    required this.teamName,
    this.stripeCustomerId,
    this.isPremium,
    this.premiumExpiresAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) =>
      _$UserFromJson(json);

  Map<String, dynamic> toJson() => _$UserToJson(this);

  @override
  String toString() =>
      'User(id: $id, email: $email, role: $role, firstName: $firstName, lastName: $lastName, teamName: $teamName)';
}

@JsonSerializable()
class Location {
  final double lat;
  final double lng;

  Location({
    required this.lat,
    required this.lng,
  });

  factory Location.fromJson(Map<String, dynamic> json) =>
      _$LocationFromJson(json);

  Map<String, dynamic> toJson() => _$LocationToJson(this);

  @override
  String toString() => 'Location(lat: $lat, lng: $lng)';
}
