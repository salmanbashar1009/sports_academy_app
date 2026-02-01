class LoginResponse {
  final bool success;
  final String message;
  final LoginData data;

  LoginResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: LoginData.fromJson(json['data'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data.toJson(),
    };
  }
}

class LoginData {
  final String accessToken;
  final String refreshToken;
  final User user;
  final String? sport;

  LoginData({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
    this.sport,
  });

  factory LoginData.fromJson(Map<String, dynamic> json) {
    return LoginData(
      accessToken: json['accessToken'] ?? '',
      refreshToken: json['refreshToken'] ?? '',
      user: User.fromJson(json['user'] ?? {}),
      sport: json['sport'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'user': user.toJson(),
      'sport': sport,
    };
  }
}

class User {
  final String id;
  final String email;
  final String signInMethod;
  final String? imageUrl;
  final String firstName;
  final String lastName;
  final String? dateOfBirth;
  final String? gender;
  final Phone? phone;
  final String? location;
  final String? otp;
  final String? otpExpiresIn;
  final String role;
  final Team? team;
  final String? parentInvitationToken;
  final String? invitationToken; // Added field
  final bool isPremium;
  final String? premiumExpiresAt;

  // Convenience fields for controller
  final String? teamName;
  final String? sport;
  final String? teamId;
  final List<dynamic>? myCreatedTeams;

  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    required this.id,
    required this.email,
    required this.signInMethod,
    this.imageUrl,
    required this.firstName,
    required this.lastName,
    this.dateOfBirth,
    this.gender,
    this.phone,
    this.location,
    this.otp,
    this.otpExpiresIn,
    required this.role,
    this.team,
    this.parentInvitationToken,
    this.invitationToken,
    required this.isPremium,
    this.premiumExpiresAt,
    this.teamName,
    this.sport,
    this.teamId,
    this.myCreatedTeams,
    required this.createdAt,
    required this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id'] ?? '',
      email: json['email'] ?? '',
      signInMethod: json['signInMethod'] ?? '',
      imageUrl: json['imageUrl'],
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      dateOfBirth: json['dateOfBirth'],
      gender: json['gender'],
      phone: json['phone'] != null ? Phone.fromJson(json['phone']) : null,
      location: json['location'],
      otp: json['otp'],
      otpExpiresIn: json['otpExpiresIn'],
      role: json['role'] ?? '',
      team: json['team'] != null ? Team.fromJson(json['team']) : null,
      parentInvitationToken: json['parentInvitationToken'],
      invitationToken: json['invitationToken'],
      isPremium: json['isPremium'] ?? false,
      premiumExpiresAt: json['premiumExpiresAt'],
      teamName: json['teamName'],
      sport: json['sport'],
      teamId: json['teamId'],
      myCreatedTeams: json['myCreatedTeams'],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'email': email,
      'signInMethod': signInMethod,
      'imageUrl': imageUrl,
      'firstName': firstName,
      'lastName': lastName,
      'dateOfBirth': dateOfBirth,
      'gender': gender,
      'phone': phone?.toJson(),
      'location': location,
      'otp': otp,
      'otpExpiresIn': otpExpiresIn,
      'role': role,
      'team': team?.toJson(),
      'parentInvitationToken': parentInvitationToken,
      'invitationToken': invitationToken,
      'isPremium': isPremium,
      'premiumExpiresAt': premiumExpiresAt,
      'teamName': teamName,
      'sport': sport,
      'teamId': teamId,
      'myCreatedTeams': myCreatedTeams,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

class Phone {
  final String? flag;
  final String? code;
  final String? number;

  Phone({this.flag, this.code, this.number});

  factory Phone.fromJson(Map<String, dynamic> json) {
    return Phone(
      flag: json['flag'],
      code: json['code'],
      number: json['number'],
    );
  }

  Map<String, dynamic> toJson() => {
        'flag': flag,
        'code': code,
        'number': number,
      };
}

class Team {
  final String id;
  final String creatorId;
  final String teamName;
  final String sport;
  final String invitationToken;
  final List<dynamic> members;
  final int? v;
  final DateTime createdAt;
  final DateTime updatedAt;

  Team({
    required this.id,
    required this.creatorId,
    required this.teamName,
    required this.sport,
    required this.invitationToken,
    required this.members,
    this.v,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Team.fromJson(Map<String, dynamic> json) {
    return Team(
      id: json['_id'] ?? '',
      creatorId: json['creatorId'] ?? '',
      teamName: json['teamName'] ?? '',
      sport: json['sport'] ?? '',
      invitationToken: json['invitationToken'] ?? '',
      members: json['members'] ?? [],
      v: json['__v'],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'creatorId': creatorId,
      'teamName': teamName,
      'sport': sport,
      'invitationToken': invitationToken,
      'members': members,
      '__v': v,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
