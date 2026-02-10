class PlayerAnalyticsModel {
  final bool success;
  final String message;
  final PlayerAnalyticsData data;

  PlayerAnalyticsModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory PlayerAnalyticsModel.fromJson(Map<String, dynamic> json) {
    return PlayerAnalyticsModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: PlayerAnalyticsData.fromJson(json['data'] ?? {}),
    );
  }
}

class PlayerAnalyticsData {
  final String lastActive;
  final AttendanceSummary attendanceSummary;
  final List<PlayerMatch> playerMatches;
  final int personalSessions;

  PlayerAnalyticsData({
    required this.lastActive,
    required this.attendanceSummary,
    required this.playerMatches,
    required this.personalSessions,
  });

  factory PlayerAnalyticsData.fromJson(Map<String, dynamic> json) {
    return PlayerAnalyticsData(
      lastActive: json['lastActive'] ?? '',
      attendanceSummary: AttendanceSummary.fromJson(
        json['attendanceSummery'] ?? {},
      ),
      playerMatches:
          (json['playerMatches'] as List?)
              ?.map((e) => PlayerMatch.fromJson(e))
              .toList() ??
          [],
      personalSessions: json['personalSessions'] ?? 0,
    );
  }

  // Helper getter for formatted last active date
  DateTime? get lastActiveDate {
    try {
      return DateTime.parse(lastActive);
    } catch (e) {
      return null;
    }
  }
}

class AttendanceSummary {
  final Player player;
  final String teamId;
  final AttendanceStats matchAttendance;
  final AttendanceStats trainingAttendance;
  final AttendanceStats gymAttendance;
  final AttendanceStats recoveryAttendance;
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
      player: Player.fromJson(json['player'] ?? {}),
      teamId: json['teamId'] ?? '',
      matchAttendance: AttendanceStats.fromJson(json['matchAttendance'] ?? {}),
      trainingAttendance: AttendanceStats.fromJson(
        json['trainingAttendance'] ?? {},
      ),
      gymAttendance: AttendanceStats.fromJson(json['gymAttendance'] ?? {}),
      recoveryAttendance: AttendanceStats.fromJson(
        json['recoveryAttendance'] ?? {},
      ),
      overallPercentage: (json['overallPercentage'] ?? 0).toDouble(),
    );
  }
}

class Player {
  final String id;
  final String firstName;
  final String lastName;

  Player({required this.id, required this.firstName, required this.lastName});

  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      id: json['id'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
    );
  }

  String get fullName => '$firstName $lastName';
}

class AttendanceStats {
  final int total;
  final int attended;
  final int missed;
  final double percentage;

  AttendanceStats({
    required this.total,
    required this.attended,
    required this.missed,
    required this.percentage,
  });

  factory AttendanceStats.fromJson(Map<String, dynamic> json) {
    return AttendanceStats(
      total: json['total'] ?? 0,
      attended: json['attended'] ?? 0,
      missed: json['missed'] ?? 0,
      percentage: (json['percentage'] ?? 0).toDouble(),
    );
  }
}

class PlayerMatch {
  final String id;
  final String dateTime;
  final String locationName;
  final String opponentTeamName;
  final String competition;

  PlayerMatch({
    required this.id,
    required this.dateTime,
    required this.locationName,
    required this.opponentTeamName,
    required this.competition,
  });

  factory PlayerMatch.fromJson(Map<String, dynamic> json) {
    return PlayerMatch(
      id: json['id'] ?? json['_id'] ?? '',
      dateTime: json['dateTime'] ?? '',
      locationName: json['locationName'] ?? '',
      opponentTeamName: json['opponentTeamName'] ?? '',
      competition: json['competition'] ?? '',
    );
  }

  // Helper getter for formatted date
  DateTime? get matchDate {
    try {
      return DateTime.parse(dateTime);
    } catch (e) {
      return null;
    }
  }

  // Helper getter for formatted competition type
  String get formattedCompetition {
    switch (competition.toLowerCase()) {
      case 'cup':
        return 'Cup';
      case 'challengegame':
        return 'Challenge Game';
      case 'league':
        return 'League Match';
      default:
        return competition;
    }
  }
}
