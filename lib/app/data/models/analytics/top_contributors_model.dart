import 'attendance_analytics_model.dart';

class TopContributorsModel {
  final bool success;
  final String message;
  final List<TopContributor> data;

  TopContributorsModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory TopContributorsModel.fromJson(Map<String, dynamic> json) {
    return TopContributorsModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] as List?)
              ?.map((e) => TopContributor.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class TopContributor {
  final Player player;
  final double overallAttendance;
  final int rank;

  TopContributor({
    required this.player,
    required this.overallAttendance,
    required this.rank,
  });

  factory TopContributor.fromJson(Map<String, dynamic> json) {
    return TopContributor(
      player: Player.fromJson(json['player'] ?? {}),
      overallAttendance: (json['overallAttendance'] ?? 0).toDouble(),
      rank: json['rank'] ?? 0,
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
