import 'dart:io';

abstract class SessionRequest {
  String get teamId;
  String get dateTime; // ISO 8601 string
  Map<String, dynamic> toJson();

  // Common optional fields
  String? coachId;
  Map<String, dynamic>? location; // { "lat": double, "lng": double }
  String? locationName;
  String? note;
  bool? isRepeatSession;
  List<File>? mediaFiles; // handled separately in multipart
}

// ──────────────────────────────────────────────

class MatchSessionRequest implements SessionRequest {
  @override
  final String teamId;
  @override
  final String dateTime;

  final String sport;           // "soccer", "gaelic", etc.
  final String competition;
  final String opponentTeamName;

  @override
  String? coachId;
  @override
  Map<String, dynamic>? location;
  @override
  String? locationName;
  @override
  String? note;
  @override
  List<File>? mediaFiles;

  MatchSessionRequest({
    required this.teamId,
    required this.dateTime,
    required this.sport,
    required this.competition,
    required this.opponentTeamName,
    this.coachId,
    this.location,
    this.locationName,
    this.note,
    this.mediaFiles,
  });

  @override
  Map<String, dynamic> toJson() {
    return {
      'teamId': teamId,
      'dateTime': dateTime,
      'sport': sport,
      'competition': competition,
      'opponentTeamName': opponentTeamName,
      if (coachId != null) 'coachId': coachId,
      if (location != null) 'location': location,
      if (locationName?.isNotEmpty ?? false) 'locationName': locationName,
      if (note?.isNotEmpty ?? false) 'note': note,
    };
  }

  @override
  bool? isRepeatSession;
}

// ──────────────────────────────────────────────

class TrainingSessionRequest implements SessionRequest {
  @override
  final String teamId;
  @override
  final String dateTime;

  final String intensity; // "light" | "medium" | "hard"
  @override
  final bool isRepeatSession;

  @override
  String? coachId; // usually required for training
  @override
  Map<String, dynamic>? location;
  @override
  String? locationName;
  @override
  String? note;
  @override
  List<File>? mediaFiles;

  TrainingSessionRequest({
    required this.teamId,
    required this.dateTime,
    required this.intensity,
    required this.isRepeatSession,
    this.coachId,
    this.location,
    this.locationName,
    this.note,
    this.mediaFiles,
  }) {
    // Optional: coachId is practically required
    coachId ??= ''; // or throw if you want strict validation
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'teamId': teamId,
      'dateTime': dateTime,
      'intensity': intensity,
      'isRepeatSession': isRepeatSession,
      if (coachId?.isNotEmpty ?? false) 'coachId': coachId,
      if (location != null) 'location': location,
      if (locationName?.isNotEmpty ?? false) 'locationName': locationName,
      if (note?.isNotEmpty ?? false) 'note': note,
    };
  }

  @override
  set isRepeatSession(bool? isRepeatSession) {
    // TODO: implement isRepeatSession
  }
}

// You can continue with RecoverySessionRequest and GymSessionRequest...