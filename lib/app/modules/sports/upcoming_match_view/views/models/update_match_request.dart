class UpdateMatchRequest {
  final String? note;
  final String? formation;
  final String? formationNote;
  final List<PlayerMatchup>? playerMatchups;
  final String? playerMatchupNote;
  final String? restartNote;
  final List<MatchdayChecklistItem>? matchdayChecklist;
  final String? setPiecesNote;

  final double? latitude;
  final double? longitude;
  final String? locationName;

  final String? opponentTeamName;
  final List<String>? mainPlayers;
  final List<String>? reservePlayers;

  final DateTime? dateTime;
  final String? competition; // e.g. challengeGame
  final String? matchResult; // win | draw | loss

  UpdateMatchRequest({
    this.note,
    this.formation,
    this.formationNote,
    this.playerMatchups,
    this.playerMatchupNote,
    this.restartNote,
    this.matchdayChecklist,
    this.setPiecesNote,
    this.latitude,
    this.longitude,
    this.locationName,
    this.opponentTeamName,
    this.mainPlayers,
    this.reservePlayers,
    this.dateTime,
    this.competition,
    this.matchResult,
  });

  /// For multipart/form-data
  Map<String, dynamic> toFormData() {
    final data = <String, dynamic>{};

    if (note != null) data["note"] = note;
    if (formation != null) data["formation"] = formation;
    if (formationNote != null) data["formationNote"] = formationNote;
    if (playerMatchupNote != null) data["playerMatchupNote"] = playerMatchupNote;
    if (restartNote != null) data["restartNote"] = restartNote;
    if (setPiecesNote != null) data["setPiecesNote"] = setPiecesNote;

    if (playerMatchups != null) {
      data["playerMatchups"] =
          playerMatchups!.map((e) => e.toJson()).toList();
    }

    if (matchdayChecklist != null) {
      data["matchdayChecklist"] =
          matchdayChecklist!.map((e) => e.toJson()).toList();
    }

    if (latitude != null && longitude != null) {
      data["location"] = {
        "lat": latitude,
        "lng": longitude,
      };
    }

    if (locationName != null) data["locationName"] = locationName;
    if (opponentTeamName != null) data["opponentTeamName"] = opponentTeamName;

    if (mainPlayers != null) data["mainPlayers"] = mainPlayers;
    if (reservePlayers != null) data["reservePlayers"] = reservePlayers;

    if (dateTime != null) {
      data["dateTime"] = dateTime!.toUtc().toIso8601String();
    }

    if (competition != null) data["competition"] = competition;
    if (matchResult != null) data["matchResult"] = matchResult;

    return data;
  }
}


class MatchdayChecklistItem {
  final String pointName;
  final bool checked;

  MatchdayChecklistItem({
    required this.pointName,
    required this.checked,
  });

  Map<String, dynamic> toJson() => {
    "pointName": pointName,
    "checked": checked,
  };

  factory MatchdayChecklistItem.fromJson(Map<String, dynamic> json) {
    return MatchdayChecklistItem(
      pointName: json["pointName"] ?? "",
      checked: json["checked"] ?? false,
    );
  }
}


class PlayerMatchup {
  final String player;
  final String opponentPlayer;

  PlayerMatchup({
    required this.player,
    required this.opponentPlayer,
  });

  Map<String, dynamic> toJson() => {
    "player": player,
    "opponentPlayer": opponentPlayer,
  };

  factory PlayerMatchup.fromJson(Map<String, dynamic> json) {
    return PlayerMatchup(
      player: json["player"] ?? "",
      opponentPlayer: json["opponentPlayer"] ?? "",
    );
  }
}
