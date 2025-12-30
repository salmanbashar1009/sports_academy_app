class TeamResponse {
  final List<TeamMember> teamMembers;

  TeamResponse({required this.teamMembers});

  factory TeamResponse.fromJson(Map<String, dynamic> json) {
    return TeamResponse(
      teamMembers: (json['teamMembers'] as List?)
          ?.map((e) => TeamMember.fromJson(e))
          .toList() ?? [],
    );
  }
}

class TeamMember {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final int attendance;

  TeamMember({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.attendance,
  });

  factory TeamMember.fromJson(Map<String, dynamic> json) {
    return TeamMember(
      id: json['_id'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['email'] ?? '',
      attendance: json['attendance'] ?? 0,
    );
  }
}
