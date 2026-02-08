class Match {
  final String id;
  final String teamA;
  final String teamB;
  final String result;
  final DateTime date;
  final String locationName;
  final String sport;
  final String competition;

  Match({
    required this.id,
    required this.teamA,
    required this.teamB,
    required this.result,
    required this.date,
    this.locationName = 'TBD',
    this.sport = 'soccer',
    this.competition = 'Match',
  });
}
