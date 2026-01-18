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
  final AttendancePercentage attendancePercentage;
  final List<PlayerMatch> playerMatches;
  final int personalSessions;

  PlayerAnalyticsData({
    required this.lastActive,
    required this.attendancePercentage,
    required this.playerMatches,
    required this.personalSessions,
  });

  factory PlayerAnalyticsData.fromJson(Map<String, dynamic> json) {
    return PlayerAnalyticsData(
      lastActive: json['lastActive'] ?? '',
      attendancePercentage: AttendancePercentage.fromJson(
        json['attendancePercentage'] ?? {},
      ),
      playerMatches: (json['playerMatches'] as List?)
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

class AttendancePercentage {
  final double matchAttendance;
  final double trainingAttendance;
  final double gymAttendance;
  final double recoveryAttendance;
  final double averagePercentage;

  AttendancePercentage({
    required this.matchAttendance,
    required this.trainingAttendance,
    required this.gymAttendance,
    required this.recoveryAttendance,
    required this.averagePercentage,
  });

  factory AttendancePercentage.fromJson(Map<String, dynamic> json) {
    return AttendancePercentage(
      matchAttendance: (json['matchAttendance'] ?? 0).toDouble(),
      trainingAttendance: (json['trainingAttendance'] ?? 0).toDouble(),
      gymAttendance: (json['gymAttendance'] ?? 0).toDouble(),
      recoveryAttendance: (json['recoveryAttendance'] ?? 0).toDouble(),
      averagePercentage: (json['averagePercentage'] ?? 0).toDouble(),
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
