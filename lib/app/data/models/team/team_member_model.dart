class TeamMember {
  final String userId;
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
      userId: json['userId'] ?? '',
      status: json['status'] ?? 'pending',
      joinedAt: json['joinedAt'] != null
          ? DateTime.parse(json['joinedAt'])
          : DateTime.now(),
      position: json['position'],
      permissions: json['permissions'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'status': status,
      'joinedAt': joinedAt.toIso8601String(),
      'position': position,
      'permissions': permissions,
    };
  }
}
