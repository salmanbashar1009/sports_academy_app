class FitnessAnalyticsResponse {
  final bool success;
  final String message;
  final Map<String, List<PlayerFitnessScore>> data;

  FitnessAnalyticsResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory FitnessAnalyticsResponse.fromJson(Map<String, dynamic> json) {
    final Map<String, List<PlayerFitnessScore>> parsedData = {};

    if (json['data'] is Map<String, dynamic>) {
      (json['data'] as Map<String, dynamic>).forEach((testName, scores) {
        if (scores is List) {
          parsedData[testName] = scores
              .map(
                (e) => PlayerFitnessScore.fromJson(e as Map<String, dynamic>),
              )
              .toList();
        }
      });
    }

    return FitnessAnalyticsResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: parsedData,
    );
  }
}

class PlayerFitnessScore {
  final String playerId;
  final String firstName;
  final String lastName;
  final double score;
  final DateTime date;
  final double? change;
  final int rank;
  final String medal;

  PlayerFitnessScore({
    required this.playerId,
    required this.firstName,
    required this.lastName,
    required this.score,
    required this.date,
    this.change,
    required this.rank,
    required this.medal,
  });

  String get fullName => '$firstName $lastName';

  factory PlayerFitnessScore.fromJson(Map<String, dynamic> json) {
    return PlayerFitnessScore(
      playerId: json['playerId'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      score: (json['score'] as num?)?.toDouble() ?? 0.0,
      date: json['date'] != null
          ? DateTime.parse(json['date'])
          : DateTime.now(),
      change: (json['change'] as num?)?.toDouble(),
      rank: json['rank'] ?? 0,
      medal: json['medal'] ?? 'bronze',
    );
  }

  // Helper getter for medal color
  String getMedalColor() {
    switch (medal.toLowerCase()) {
      case 'gold':
        return '#FFD700';
      case 'silver':
        return '#C0C0C0';
      case 'bronze':
        return '#CD7F32';
      default:
        return '#E0E0E0';
    }
  }
}
