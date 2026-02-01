class TeamMemberResponse {
  final bool success;
  final String message;
  final TeamData data;

  TeamMemberResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory TeamMemberResponse.fromJson(Map<String, dynamic> json) {
    return TeamMemberResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: TeamData.fromJson(json['data'] ?? {}),
    );
  }
}

class TeamData {
  final String id;
  final String creatorId;
  final String teamName;
  final String sport;
  final String invitationToken;
  final List<TeamMember> members;
  final DateTime createdAt;
  final DateTime updatedAt;

  TeamData({
    required this.id,
    required this.creatorId,
    required this.teamName,
    required this.sport,
    required this.invitationToken,
    required this.members,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TeamData.fromJson(Map<String, dynamic> json) {
    return TeamData(
      id: json['_id'] ?? '',
      creatorId: json['creatorId'] ?? '',
      teamName: json['teamName'] ?? '',
      sport: json['sport'] ?? '',
      invitationToken: json['invitationToken'] ?? '',
      members: json['members'] != null
          ? (json['members'] as List)
                .map((m) => TeamMember.fromJson(m as Map<String, dynamic>))
                .toList()
          : [],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
    );
  }
}

class TeamMember {
  final UserData userId;
  final String status;
  final DateTime joinedAt;
  final String? position;
  final Map<String, dynamic>? permissions;

  TeamMember({
    required this.userId,
    required this.status,
    required this.joinedAt,
    this.position,
    this.permissions,
  });

  factory TeamMember.fromJson(Map<String, dynamic> json) {
    return TeamMember(
      userId: json['userId'] != null
          ? UserData.fromJson(json['userId'] as Map<String, dynamic>)
          : UserData(id: '', firstName: '', lastName: '', email: '', role: ''),
      status: json['status'] ?? 'pending',
      joinedAt: json['joinedAt'] != null
          ? DateTime.parse(json['joinedAt'])
          : DateTime.now(),
      position: json['position'],
      permissions: json['permissions'] as Map<String, dynamic>?,
    );
  }

  String get fullName => '${userId.firstName} ${userId.lastName}'.trim();
}

class UserData {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String role;

  UserData({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.role,
  });

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      id: json['_id'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? '',
    );
  }
}
