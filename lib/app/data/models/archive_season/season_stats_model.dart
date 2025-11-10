
// season_stats_model.dart
class SeasonStats {
  final int avgTrainingAttendance;
  final int avgMatchAttendance;
  final String topPerformer;
  final int totalMatches;
  final int totalTrainings;
  final String performanceTrend;

  SeasonStats({
    required this.avgTrainingAttendance,
    required this.avgMatchAttendance,
    required this.topPerformer,
    required this.totalMatches,
    required this.totalTrainings,
    required this.performanceTrend,
  });

  factory SeasonStats.fromJson(Map<String, dynamic> json) {
    return SeasonStats(
      avgTrainingAttendance: json['avgTrainingAttendance'] ?? 0,
      avgMatchAttendance: json['avgMatchAttendance'] ?? 0,
      topPerformer: json['topPerformer'] ?? '',
      totalMatches: json['totalMatches'] ?? 0,
      totalTrainings: json['totalTrainings'] ?? 0,
      performanceTrend: json['performanceTrend'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'avgTrainingAttendance': avgTrainingAttendance,
      'avgMatchAttendance': avgMatchAttendance,
      'topPerformer': topPerformer,
      'totalMatches': totalMatches,
      'totalTrainings': totalTrainings,
      'performanceTrend': performanceTrend,
    };
  }
}