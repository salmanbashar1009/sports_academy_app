class PersonalSessionCount {
  final Player player;
  final int sessionCount;

  PersonalSessionCount({required this.player, required this.sessionCount});

  factory PersonalSessionCount.fromJson(Map<String, dynamic> json) {
    return PersonalSessionCount(
      player: Player.fromJson(json['player'] ?? {}),
      sessionCount: json['sessionCount'] ?? 0,
    );
  }

  // Helper getter for display name
  String get displayName {
    final firstName = player.firstName;
    final lastName = player.lastName;
    if (lastName.isEmpty) {
      return firstName;
    }
    return '$firstName $lastName'.trim();
  }
}

class Player {
  final String id;
  final String firstName;
  final String lastName;
  final String? imageUrl;

  Player({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.imageUrl,
  });

  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      id: json['_id'] ?? json['id'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      imageUrl: json['imageUrl'],
    );
  }
}

class AttendanceAnalyticsModel {
  final bool success;
  final String message;
  final AttendanceData data;

  AttendanceAnalyticsModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory AttendanceAnalyticsModel.fromJson(Map<String, dynamic> json) {
    return AttendanceAnalyticsModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: AttendanceData.fromJson(json['data'] ?? {}),
    );
  }
}

class AttendanceData {
  final List<PlayerAttendance> matchSessionsAttendances;
  final List<PlayerAttendance> gymSessionAttendances;
  final List<PlayerAttendance> recoverySessionAttendances;
  final List<PlayerAttendance> trainingSessionAttendances;
  final List<PersonalSessionCount> personalSessionsData;

  AttendanceData({
    required this.matchSessionsAttendances,
    required this.gymSessionAttendances,
    required this.recoverySessionAttendances,
    required this.trainingSessionAttendances,
    this.personalSessionsData = const [],
  });

  factory AttendanceData.fromJson(Map<String, dynamic> json) {
    return AttendanceData(
      matchSessionsAttendances:
          (json['matchSessionsAttendances'] as List?)
              ?.map((e) => PlayerAttendance.fromJson(e))
              .toList() ??
          [],
      gymSessionAttendances:
          (json['gymSessionAttendances'] as List?)
              ?.map((e) => PlayerAttendance.fromJson(e))
              .toList() ??
          [],
      recoverySessionAttendances:
          (json['recoverySessionAttendances'] as List?)
              ?.map((e) => PlayerAttendance.fromJson(e))
              .toList() ??
          [],
      trainingSessionAttendances:
          (json['trainingSessionAttendances'] as List?)
              ?.map((e) => PlayerAttendance.fromJson(e))
              .toList() ??
          [],
      personalSessionsData:
          (json['personalSessionsData'] as List?)
              ?.map((e) => PersonalSessionCount.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class PlayerAttendance {
  final Player player;
  final double attendancePercentage;

  PlayerAttendance({required this.player, required this.attendancePercentage});

  factory PlayerAttendance.fromJson(Map<String, dynamic> json) {
    return PlayerAttendance(
      player: Player.fromJson(json['player'] ?? {}),
      attendancePercentage: (json['attendancePercentage'] ?? 0).toDouble(),
    );
  }

  // Helper getter for display name
  String get displayName {
    final firstName = player.firstName;
    final lastName = player.lastName;
    if (lastName.isEmpty) {
      return firstName;
    }
    return '$firstName $lastName'.trim();
  }
}
