import 'package:flutter/foundation.dart';

class AttendanceResponse {
  final bool success;
  final String message;
  final AttendanceData data;

  AttendanceResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory AttendanceResponse.fromJson(Map<String, dynamic> json) {
    return AttendanceResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: AttendanceData.fromList(json['data'] as List<dynamic>? ?? []),
    );
  }
}

class AttendanceData {
  final List<PlayerAttendance> matchSessionsAttendances;
  final List<PlayerAttendance> gymSessionAttendances;
  final List<PlayerAttendance> recoverySessionAttendances;
  final List<PlayerAttendance> trainingSessionAttendances;

  AttendanceData({
    required this.matchSessionsAttendances,
    required this.gymSessionAttendances,
    required this.recoverySessionAttendances,
    required this.trainingSessionAttendances,
  });

  factory AttendanceData.fromList(List<dynamic> list) {
    debugPrint('🔍 Parsing AttendanceData from List with ${list.length} items');

    List<PlayerAttendance> matches = [];
    List<PlayerAttendance> training = [];
    List<PlayerAttendance> gym = [];
    List<PlayerAttendance> recovery = [];

    for (var item in list) {
      // Parse player info
      // Use playerId as the ID for consistency with other parts of the app if needed
      var player = AttendancePlayer(
        id: item['playerId'] ?? item['_id'] ?? '',
        firstName: item['firstName'] ?? '',
        lastName: item['lastName'] ?? '',
        imageUrl:
            item['imageUrl'], // Might not be in response, but valid to keep
      );

      var sessionStats = item['sessionStats'] ?? {};
      var matchStatsData = item['matchStats'] ?? {};

      // Match Stats - Prioritize 'matchStats' object from root of item
      double matchRate =
          (matchStatsData['attendanceRate'] as num?)?.toDouble() ??
          (sessionStats['match']?['attendanceRate'] as num?)?.toDouble() ??
          0.0;
      matches.add(
        PlayerAttendance(player: player, attendancePercentage: matchRate),
      );

      // Training Stats
      double trainingRate =
          (sessionStats['training']?['attendanceRate'] as num?)?.toDouble() ??
          0.0;
      training.add(
        PlayerAttendance(player: player, attendancePercentage: trainingRate),
      );

      // Gym Stats
      double gymRate =
          (sessionStats['gym']?['attendanceRate'] as num?)?.toDouble() ?? 0.0;
      gym.add(PlayerAttendance(player: player, attendancePercentage: gymRate));

      // Recovery Stats
      double recoveryRate =
          (sessionStats['recovery']?['attendanceRate'] as num?)?.toDouble() ??
          0.0;
      recovery.add(
        PlayerAttendance(player: player, attendancePercentage: recoveryRate),
      );
    }

    return AttendanceData(
      matchSessionsAttendances: matches,
      gymSessionAttendances: gym,
      recoverySessionAttendances: recovery,
      trainingSessionAttendances: training,
    );
  }

  // Deprecated or fallback fromJson for compatibility if needed,
  // but better to rely on fromList for the new API.
  factory AttendanceData.fromJson(Map<String, dynamic> json) {
    if (json.isEmpty) {
      return AttendanceData(
        matchSessionsAttendances: [],
        gymSessionAttendances: [],
        recoverySessionAttendances: [],
        trainingSessionAttendances: [],
      );
    }
    // If by chance the API returns the old structure, or we are testing
    // This is just a safe fallback or could be implemented to call fromList if json has a list inside
    return AttendanceData(
      matchSessionsAttendances: [],
      gymSessionAttendances: [],
      recoverySessionAttendances: [],
      trainingSessionAttendances: [],
    );
  }

  /// Calculate average attendance for match sessions
  double get matchAverage {
    if (matchSessionsAttendances.isEmpty) return 0;
    double sum = matchSessionsAttendances.fold(
      0,
      (prev, e) => prev + (e.attendancePercentage ?? 0),
    );
    return sum / matchSessionsAttendances.length;
  }

  /// Calculate average attendance for gym sessions
  double get gymAverage {
    if (gymSessionAttendances.isEmpty) return 0;
    double sum = gymSessionAttendances.fold(
      0,
      (prev, e) => prev + (e.attendancePercentage ?? 0),
    );
    return sum / gymSessionAttendances.length;
  }

  /// Calculate average attendance for recovery sessions
  double get recoveryAverage {
    if (recoverySessionAttendances.isEmpty) return 0;
    double sum = recoverySessionAttendances.fold(
      0,
      (prev, e) => prev + (e.attendancePercentage ?? 0),
    );
    return sum / recoverySessionAttendances.length;
  }

  /// Calculate average attendance for training sessions
  double get trainingAverage {
    if (trainingSessionAttendances.isEmpty) return 0;
    double sum = trainingSessionAttendances.fold(
      0,
      (prev, e) => prev + (e.attendancePercentage ?? 0),
    );
    return sum / trainingSessionAttendances.length;
  }

  /// Calculate overall average attendance across all session types
  double get overallAverage {
    // This simple average of averages might not be statistically perfect (Simpson's paradox),
    // but without total sessions counts for weights, it's a reasonable approximation for this view.
    // Alternatively, we could sum all percentages and divide by total * 4, but let's keep it consistent.

    // Better: Avg of the 4 averages, or average of all individual attendances?
    // The previous implementation concated all lists.
    List<PlayerAttendance> allAttendances = [
      ...matchSessionsAttendances,
      ...gymSessionAttendances,
      ...recoverySessionAttendances,
      ...trainingSessionAttendances,
    ];

    if (allAttendances.isEmpty) return 0;
    double sum = allAttendances.fold(
      0,
      (prev, e) => prev + (e.attendancePercentage ?? 0),
    );
    return sum / allAttendances.length;
  }
}

class PlayerAttendance {
  final AttendancePlayer player;
  final double? attendancePercentage;

  PlayerAttendance({required this.player, this.attendancePercentage});

  factory PlayerAttendance.fromJson(Map<String, dynamic> json) {
    return PlayerAttendance(
      player: AttendancePlayer.fromJson(json['player'] ?? {}),
      attendancePercentage: (json['attendancePercentage'] as num?)?.toDouble(),
    );
  }
}

class AttendancePlayer {
  final String id;
  final String firstName;
  final String lastName;
  final String? imageUrl;

  AttendancePlayer({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.imageUrl,
  });

  String get fullName => '$firstName${lastName.isNotEmpty ? ' $lastName' : ''}';

  factory AttendancePlayer.fromJson(Map<String, dynamic> json) {
    return AttendancePlayer(
      id: json['_id'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      imageUrl: json['imageUrl'],
    );
  }
}
