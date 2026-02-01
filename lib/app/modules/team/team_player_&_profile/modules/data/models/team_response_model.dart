class TeamResponse {
  final String id;
  final String teamName;
  final String sport;
  final String creatorId;
  final String invitationToken;
  final List<TeamMember> members;
  final String createdAt;
  final String updatedAt;

  TeamResponse({
    required this.id,
    required this.teamName,
    required this.sport,
    required this.creatorId,
    required this.invitationToken,
    required this.members,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TeamResponse.fromJson(Map<String, dynamic> json) {
    return TeamResponse(
      id: json['_id'] ?? '',
      teamName: json['teamName'] ?? '',
      sport: json['sport'] ?? '',
      creatorId: json['creatorId'] ?? '',
      invitationToken: json['invitationToken'] ?? '',
      members:
          (json['members'] as List?)
              ?.map((e) => TeamMember.fromJson(e))
              .toList() ??
          [],
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }
}

class TeamMember {
  final String userId;
  final String firstName;
  final String lastName;
  final String email;
  final String role;
  final String status;
  final String joinedAt;

  TeamMember({
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.role,
    required this.status,
    required this.joinedAt,
  });

  factory TeamMember.fromJson(Map<String, dynamic> json) {
    final userIdData = json['userId'] as Map<String, dynamic>?;
    return TeamMember(
      userId: userIdData?['_id'] ?? '',
      firstName: userIdData?['firstName'] ?? '',
      lastName: userIdData?['lastName'] ?? '',
      email: userIdData?['email'] ?? '',
      role: userIdData?['role'] ?? 'player',
      status: json['status'] ?? 'pending',
      joinedAt: json['joinedAt'] ?? '',
    );
  }

  /// Get full name
  String get fullName => '$firstName $lastName';
}
