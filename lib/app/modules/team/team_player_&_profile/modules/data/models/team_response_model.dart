class TeamResponse {
  final List<TeamMember> teamMembers;
  final List<PendingMember> pendingMembers;

  TeamResponse({required this.teamMembers, required this.pendingMembers});

  factory TeamResponse.fromJson(Map<String, dynamic> json) {
    return TeamResponse(
      teamMembers:
          (json['teamMembers'] as List?)
              ?.map((e) => TeamMember.fromJson(e))
              .toList() ??
          [],
      pendingMembers:
          (json['pendingMembers'] as List?)
              ?.map((e) => PendingMember.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class TeamMember {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final int attendance;
  final String? imageUrl;

  TeamMember({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.attendance,
    this.imageUrl,
  });

  factory TeamMember.fromJson(Map<String, dynamic> json) {
    return TeamMember(
      id: json['_id'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['email'] ?? '',
      attendance: json['attendance'] ?? 0,
      imageUrl: json['imageUrl'],
    );
  }
}

class PendingMember {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String role;

  PendingMember({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.role,
  });

  factory PendingMember.fromJson(Map<String, dynamic> json) {
    return PendingMember(
      id: json['_id'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'player',
    );
  }
}
