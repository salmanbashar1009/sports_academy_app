class PlayerMatchStatsModel {
  final bool success;
  final String message;
  final List<PlayerStat> data;

  PlayerMatchStatsModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory PlayerMatchStatsModel.fromJson(Map<String, dynamic> json) {
    return PlayerMatchStatsModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] as List?)
              ?.map((e) => PlayerStat.fromJson(e))
              .toList() ??
          [],
    );
  }

  /// Get stat value by name, returns 0 if not found
  double getStatValue(String statName) {
    try {
      final stat = data.firstWhere(
        (s) => s.statName.toLowerCase() == statName.toLowerCase(),
      );
      return stat.statScore;
    } catch (e) {
      return 0;
    }
  }
}

class PlayerStat {
  final String playerId;
  final String statName;
  final double statScore;

  PlayerStat({
    required this.playerId,
    required this.statName,
    required this.statScore,
  });

  factory PlayerStat.fromJson(Map<String, dynamic> json) {
    return PlayerStat(
      playerId: json['playerId'] ?? '',
      statName: json['statName'] ?? '',
      statScore: (json['statScore'] ?? 0).toDouble(),
    );
  }
}
