class AttendanceRecord {
  final String id;
  final String playerId;
  final String firstName;
  final String lastName;
  final String? position;
  final String? email;
  final SessionStats sessionStats;
  final MatchStats matchStats;
  final OverallStats overall;

  AttendanceRecord({
    required this.id,
    required this.playerId,
    required this.firstName,
    required this.lastName,
    this.position,
    this.email,
    required this.sessionStats,
    required this.matchStats,
    required this.overall,
  });

  String get fullName => '$firstName $lastName';

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      id: json['_id'] ?? '',
      playerId: json['playerId'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      position: json['position'],
      email: json['email'] ?? json['playerId'],
      sessionStats: SessionStats.fromJson(
        json['sessionStats'] as Map<String, dynamic>? ?? {},
      ),
      matchStats: MatchStats.fromJson(
        json['matchStats'] as Map<String, dynamic>? ?? {},
      ),
      overall: OverallStats.fromJson(
        json['overall'] as Map<String, dynamic>? ?? {},
      ),
    );
  }
}

class SessionStats {
  final String? id;
  final int total;
  final int attended;

  SessionStats({this.id, required this.total, required this.attended});

  factory SessionStats.fromJson(Map<String, dynamic> json) {
    return SessionStats(
      id: json['_id'],
      total: json['total'] ?? 0,
      attended: json['attended'] ?? 0,
    );
  }
}

class MatchStats {
  final int total;
  final int attended;

  MatchStats({required this.total, required this.attended});

  factory MatchStats.fromJson(Map<String, dynamic> json) {
    return MatchStats(
      total: json['total'] ?? 0,
      attended: json['attended'] ?? 0,
    );
  }
}

class OverallStats {
  final int total;
  final int attended;
  final double? attendanceRate;

  OverallStats({
    required this.total,
    required this.attended,
    this.attendanceRate,
  });

  factory OverallStats.fromJson(Map<String, dynamic> json) {
    return OverallStats(
      total: json['total'] ?? 0,
      attended: json['attended'] ?? 0,
      attendanceRate: (json['attendanceRate'] as num?)?.toDouble(),
    );
  }
}
