class UserResponseByID {
  final bool isPremium;

  final String? coachPermissions;
  final String? strengthCoachPermissions;
  final String? statsPermissions;
  final String? selectorPermissions;
  final String? kitManPermissions;

  final String id;
  final String email;
  final String? password;
  final String signInMethod;
  final String firstName;
  final String? lastName;
  final String role;
  final List<dynamic> childOf;
  final List<dynamic> parentOf;
  final List<String> myCreatedTeams;
  final String sport;
  final String? teamName;
  final Team? team; // Added team object
  final List<dynamic> fitnessTestResults;
  final List<dynamic> injuries;

  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? v;

  final String? imageUrl;
  final Map<String, dynamic>? phone;
  final String? position;
  final String? location;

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
    required this.childOf,
    required this.parentOf,
    required this.myCreatedTeams,
    required this.sport,
    this.teamName,
    this.team,
    required this.fitnessTestResults,
    required this.injuries,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.imageUrl,
    this.phone,
    this.position,
    this.location,
  });

  factory UserResponseByID.fromJson(Map<String, dynamic> json) {
    return UserResponseByID(
      isPremium: json['isPremium'] as bool? ?? false,
      coachPermissions: json['coachPermissions'] as String?,
      strengthCoachPermissions: json['strengthCoachPermissions'] as String?,
      statsPermissions: json['statsPermissions'] as String?,
      selectorPermissions: json['selectorPermissions'] as String?,
      kitManPermissions: json['kitManPermissions'] as String?,
      id: json['_id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      password: json['password'] as String?,
      signInMethod: json['signInMethod'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String?,
      role: json['role'] as String? ?? '',
      childOf: (json['childOf'] as List<dynamic>?) ?? [],
      parentOf: (json['parentOf'] as List<dynamic>?) ?? [],
      myCreatedTeams: (json['myCreatedTeams'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      sport: json['sport'] as String? ?? '',
      teamName: json['teamName'] as String? ?? (json['team'] != null ? json['team']['teamName'] as String? : null),
      team: json['team'] != null ? Team.fromJson(json['team']) : null,
      fitnessTestResults: (json['fitnessTestResults'] as List<dynamic>?) ?? [],
      injuries: (json['injuries'] as List<dynamic>?) ?? [],
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      v: json['__v'] as int?,
      imageUrl: json['imageUrl'] as String?,
      phone: json['phone'] as Map<String, dynamic>?,
      position: json['position'] as String?,
      location: json['location'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isPremium': isPremium,
      'coachPermissions': coachPermissions,
      'strengthCoachPermissions': strengthCoachPermissions,
      'statsPermissions': statsPermissions,
      'selectorPermissions': selectorPermissions,
      'kitManPermissions': kitManPermissions,
      '_id': id,
      'email': email,
      'password': password,
      'signInMethod': signInMethod,
      'firstName': firstName,
      'lastName': lastName,
      'role': role,
      'childOf': childOf,
      'parentOf': parentOf,
      'myCreatedTeams': myCreatedTeams,
      'sport': sport,
      'teamName': teamName,
      'team': team?.toJson(),
      'fitnessTestResults': fitnessTestResults,
      'injuries': injuries,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      '__v': v,
      'imageUrl': imageUrl,
      'phone': phone,
      'position': position,
      'location': location,
    };
  }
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
