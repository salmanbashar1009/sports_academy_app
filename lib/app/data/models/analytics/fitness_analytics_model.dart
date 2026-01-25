class FitnessAnalyticsModel {
  final bool success;
  final String message;
  final List<FitnessTest> data;

  FitnessAnalyticsModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory FitnessAnalyticsModel.fromJson(Map<String, dynamic> json) {
    return FitnessAnalyticsModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data:
          (json['data'] as List?)
              ?.map((e) => FitnessTest.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class FitnessTest {
  final String testName;
  final double average;
  final List<PlayerFitnessResult> playerResults;

  FitnessTest({
    required this.testName,
    required this.average,
    required this.playerResults,
  });

  factory FitnessTest.fromJson(Map<String, dynamic> json) {
    return FitnessTest(
      testName: json['testName'] ?? '',
      average: (json['average'] ?? 0).toDouble(),
      playerResults:
          (json['playerResults'] as List?)
              ?.map((e) => PlayerFitnessResult.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class PlayerFitnessResult {
  final String playerName;
  final double score;
  final String? playerId;

  PlayerFitnessResult({
    required this.playerName,
    required this.score,
    this.playerId,
  });

  factory PlayerFitnessResult.fromJson(Map<String, dynamic> json) {
    return PlayerFitnessResult(
      playerName: json['playerName'] ?? 'Unknown',
      score: (json['score'] ?? 0).toDouble(),
      playerId: json['playerId']?.toString(),
    );
  }
}
