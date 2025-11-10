class Match {
  final String homeTeam;
  final String awayTeam;
  final String date;
  final String location;
  final String result;
  final bool isWin;
  final String score;

  Match({
    required this.homeTeam,
    required this.awayTeam,
    required this.date,
    required this.location,
    required this.result,
    required this.isWin,
    required this.score,
  });

  factory Match.fromJson(Map<String, dynamic> json) {
    return Match(
      homeTeam: json['homeTeam'] ?? '',
      awayTeam: json['awayTeam'] ?? '',
      date: json['date'] ?? '',
      location: json['location'] ?? '',
      result: json['result'] ?? '',
      isWin: json['isWin'] ?? false,
      score: json['score'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'homeTeam': homeTeam,
      'awayTeam': awayTeam,
      'date': date,
      'location': location,
      'result': result,
      'isWin': isWin,
      'score': score,
    };
  }
}