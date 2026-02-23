class ParentMatchResponse {
  final bool success;
  final String message;
  final ParentMatchData data;

  ParentMatchResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory ParentMatchResponse.fromJson(Map<String, dynamic> json) {
    return ParentMatchResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: ParentMatchData.fromJson(json['data'] ?? {}),
    );
  }
}

class ParentMatchData {
  final MetaData? meta;
  final List<ParentMatch> matches;

  ParentMatchData({this.meta, required this.matches});

  factory ParentMatchData.fromJson(Map<String, dynamic> json) {
    var list = json['data'] as List?;
    List<ParentMatch> matchesList =
        list?.map((i) => ParentMatch.fromJson(i)).toList() ?? [];

    return ParentMatchData(
      meta: json['meta'] != null ? MetaData.fromJson(json['meta']) : null,
      matches: matchesList,
    );
  }
}

class MetaData {
  final int page;
  final int limit;
  final int total;
  final int totalPage;

  MetaData({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPage,
  });

  factory MetaData.fromJson(Map<String, dynamic> json) {
    return MetaData(
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
      total: json['total'] ?? 0,
      totalPage: json['totalPage'] ?? 1,
    );
  }
}

class ParentMatch {
  final String id;
  final String teamId;
  final String sport;
  final String competition;
  final String opponentTeamName;
  final String datetime;
  final String meetAt;
  final String locationName;
  final List<MatchPlayerRecord> players;
  final String? note;
  final String teamName;
  final String status;

  ParentMatch({
    required this.id,
    required this.teamId,
    required this.sport,
    required this.competition,
    required this.opponentTeamName,
    required this.datetime,
    required this.meetAt,
    required this.locationName,
    required this.players,
    this.note,
    required this.teamName,
    required this.status,
  });

  factory ParentMatch.fromJson(Map<String, dynamic> json) {
    var pList = json['players'] as List?;
    List<MatchPlayerRecord> playersList =
        pList?.map((i) => MatchPlayerRecord.fromJson(i)).toList() ?? [];

    return ParentMatch(
      id: json['_id'] ?? '',
      teamId: json['teamId'] ?? '',
      sport: json['sport'] ?? '',
      competition: json['competition'] ?? '',
      opponentTeamName: json['opponentTeamName'] ?? '',
      datetime: json['datetime'] ?? '',
      meetAt: json['meetAt'] ?? '',
      locationName: json['locationName'] ?? '',
      players: playersList,
      note: json['note'],
      teamName: json['teamName'] ?? '',
      status: json['status'] ?? '',
    );
  }
}

class MatchPlayerRecord {
  final String id;
  final String role;
  final bool? isAttending;
  final String? absenceReason;
  final ChildInfo player;

  MatchPlayerRecord({
    required this.id,
    required this.role,
    this.isAttending,
    this.absenceReason,
    required this.player,
  });

  factory MatchPlayerRecord.fromJson(Map<String, dynamic> json) {
    return MatchPlayerRecord(
      id: json['_id'] ?? '',
      role: json['role'] ?? '',
      isAttending: json['isAttending'],
      absenceReason: json['absenceReason'],
      player: ChildInfo.fromJson(json['player'] ?? {}),
    );
  }
}

class ChildInfo {
  final String id;
  final String firstName;
  final String lastName;

  ChildInfo({
    required this.id,
    required this.firstName,
    required this.lastName,
  });

  factory ChildInfo.fromJson(Map<String, dynamic> json) {
    return ChildInfo(
      id: json['_id'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
    );
  }
}
