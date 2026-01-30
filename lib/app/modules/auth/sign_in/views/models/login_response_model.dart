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
  final String? imageUrl;
  final String firstName;
  final String? lastName;
  final String? dateOfBirth;
  final String? gender;
  final Phone? phone;
  final Location? location;
  final String? otp;
  final String? otpExpiresIn;
  final String role;
  final Team? team;
  final String? parentInvitationToken;
  final bool? isPremium;
  final String? premiumExpiresAt;
  final String? createdAt;
  final String? updatedAt;

  User({
    required this.id,
    required this.email,
    required this.signInMethod,
    this.imageUrl,
    required this.firstName,
    this.lastName,
    this.dateOfBirth,
    this.gender,
    this.phone,
    this.location,
    this.otp,
    this.otpExpiresIn,
    required this.role,
    this.team,
    this.parentInvitationToken,
    this.isPremium,
    this.premiumExpiresAt,
    this.createdAt,
    this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  Map<String, dynamic> toJson() => _$UserToJson(this);

  @override
  String toString() =>
      'User(id: $id, email: $email, role: $role, firstName: $firstName, lastName: $lastName, team: $team)';
}

@JsonSerializable()
class Team {
  @JsonKey(name: '_id')
  final String id;
  final String creatorId;
  final String teamName;
  final String sport;
  final String invitationToken;
  final List<Members>? members;
  final String? createdAt;
  final String? updatedAt;
  @JsonKey(name: '__v')
  final int? version;

  Team({
    required this.id,
    required this.creatorId,
    required this.teamName,
    required this.sport,
    required this.invitationToken,
    this.members,
    this.createdAt,
    this.updatedAt,
    this.version,
  });

  factory Team.fromJson(Map<String, dynamic> json) => _$TeamFromJson(json);

  Map<String, dynamic> toJson() => _$TeamToJson(this);

  @override
  String toString() =>
      'Team(id: $id, teamName: $teamName, sport: $sport, creatorId: $creatorId)';
}

@JsonSerializable()
class Members {
  final String userId;
  final String status;
  final String? joinedAt;
  final String? position;

  Members({
    required this.userId,
    required this.status,
    this.joinedAt,
    this.position,
  });

  factory Members.fromJson(Map<String, dynamic> json) =>
      _$MembersFromJson(json);

  Map<String, dynamic> toJson() => _$MembersToJson(this);

  @override
  String toString() =>
      'Members(userId: $userId, status: $status, position: $position)';
}

@JsonSerializable()
class Phone {
  final String? flag;
  final String? code;
  final String? number;

  Phone({this.flag, this.code, this.number});

  factory Phone.fromJson(Map<String, dynamic> json) => _$PhoneFromJson(json);

  Map<String, dynamic> toJson() => _$PhoneToJson(this);

  @override
  String toString() => 'Phone(flag: $flag, code: $code, number: $number)';
}

@JsonSerializable()
class Location {
  final int? lat;
  final int? lng;

  Location({this.lat, this.lng});

  factory Location.fromJson(Map<String, dynamic> json) =>
      _$LocationFromJson(json);

  Map<String, dynamic> toJson() => _$LocationToJson(this);

  @override
  String toString() => 'Location(lat: $lat, lng: $lng)';
}
