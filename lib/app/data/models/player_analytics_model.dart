class PlayerAnalytics {
  final String lastActive;
  final AttendanceSummary attendanceSummary;
  final List<PlayerMatch> playerMatches;
  final int personalSessions;

  PlayerAnalytics({
    required this.lastActive,
    required this.attendanceSummary,
    required this.playerMatches,
    required this.personalSessions,
  });

  factory PlayerAnalytics.fromJson(Map<String, dynamic> json) {
    return PlayerAnalytics(
      lastActive: json['lastActive'] ?? '',
      attendanceSummary: AttendanceSummary.fromJson(
        json['attendanceSummery'] ?? {},
      ),
      playerMatches:
          (json['playerMatches'] as List<dynamic>?)
              ?.map((e) => PlayerMatch.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      personalSessions: json['personalSessions'] ?? 0,
    );
  }
}

class AttendanceSummary {
  final PlayerInfo player;
  final String teamId;
  final Attendance matchAttendance;
  final Attendance trainingAttendance;
  final Attendance gymAttendance;
  final Attendance recoveryAttendance;
  final double overallPercentage;

  AttendanceSummary({
    required this.player,
    required this.teamId,
    required this.matchAttendance,
    required this.trainingAttendance,
    required this.gymAttendance,
    required this.recoveryAttendance,
    required this.overallPercentage,
  });

  factory AttendanceSummary.fromJson(Map<String, dynamic> json) {
    return AttendanceSummary(
      player: PlayerInfo.fromJson(json['player'] ?? {}),
      teamId: json['teamId'] ?? '',
      matchAttendance: Attendance.fromJson(json['matchAttendance'] ?? {}),
      trainingAttendance: Attendance.fromJson(json['trainingAttendance'] ?? {}),
      gymAttendance: Attendance.fromJson(json['gymAttendance'] ?? {}),
      recoveryAttendance: Attendance.fromJson(json['recoveryAttendance'] ?? {}),
      overallPercentage: (json['overallPercentage'] ?? 0).toDouble(),
    );
  }
}

class PlayerInfo {
  final String id;
  final String firstName;
  final String lastName;

  PlayerInfo({
    required this.id,
    required this.firstName,
    required this.lastName,
  });

  factory PlayerInfo.fromJson(Map<String, dynamic> json) {
    return PlayerInfo(
      id: json['id'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
    );
  }

  String get fullName => '$firstName $lastName';
}

class Attendance {
  final int total;
  final int attended;
  final int missed;
  final double percentage;

  Attendance({
    required this.total,
    required this.attended,
    required this.missed,
    required this.percentage,
  });

  factory Attendance.fromJson(Map<String, dynamic> json) {
    return Attendance(
      total: json['total'] ?? 0,
      attended: json['attended'] ?? 0,
      missed: json['missed'] ?? 0,
      percentage: (json['percentage'] ?? 0).toDouble(),
    );
  }

  String get displayPercentage => '${percentage.toStringAsFixed(0)}%';
}

class PlayerMatch {
  final String id;
  final String competition;
  final String opponentTeamName;
  final String locationName;

  PlayerMatch({
    required this.id,
    required this.competition,
    required this.opponentTeamName,
    required this.locationName,
  });

  factory PlayerMatch.fromJson(Map<String, dynamic> json) {
    return PlayerMatch(
      id: json['_id'] ?? '',
      competition: json['competition'] ?? '',
      opponentTeamName: json['opponentTeamName'] ?? '',
      locationName: json['locationName'] ?? '',
    );
  }
}
