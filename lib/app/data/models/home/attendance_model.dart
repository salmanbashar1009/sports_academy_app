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
      data: AttendanceData.fromJson(json['data'] ?? {}),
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

  factory AttendanceData.fromJson(Map<String, dynamic> json) {
    print('🔍 Parsing AttendanceData from JSON');
    print('📋 Available keys: ${json.keys.toList()}');

    final matchData =
        (json['matchSessionsAttendances'] as List?)
            ?.map((e) => PlayerAttendance.fromJson(e))
            .toList() ??
        [];
    final trainingData =
        (json['trainingSessionAttendances'] as List?)
            ?.map((e) => PlayerAttendance.fromJson(e))
            .toList() ??
        [];
    final gymData =
        (json['gymSessionAttendances'] as List?)
            ?.map((e) => PlayerAttendance.fromJson(e))
            .toList() ??
        [];
    final recoveryData =
        (json['recoverySessionAttendances'] as List?)
            ?.map((e) => PlayerAttendance.fromJson(e))
            .toList() ??
        [];

    print('📊 Match sessions count: ${matchData.length}');
    print('📊 Training sessions count: ${trainingData.length}');
    print('📊 Gym sessions count: ${gymData.length}');
    print('📊 Recovery sessions count: ${recoveryData.length}');

    if (matchData.isNotEmpty) {
      print(
        '📊 First match attendance: ${matchData.first.attendancePercentage}',
      );
    }

    return AttendanceData(
      matchSessionsAttendances: matchData,
      gymSessionAttendances: gymData,
      recoverySessionAttendances: recoveryData,
      trainingSessionAttendances: trainingData,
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
