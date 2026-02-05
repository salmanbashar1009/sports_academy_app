import 'dart:convert';
import 'package:bikelog_strive_app/app/modules/session_form/constants/session_form_constants.dart';
import 'package:flutter/foundation.dart';

/// Builds session data structures for API submission
class SessionFormDataBuilder {
  /// Build match session data
  static Map<String, dynamic> buildMatchSessionData({
    required String teamId,
    required String sport,
    required String competition,
    required String opponentTeamName,
    required List<String> assignPlayers,
    required DateTime sessionDateTime,
    DateTime? meetDateTime,
    required String locationName,
    required String note,
    required bool isReminder,
  }) {
    final data = <String, dynamic>{};

    // Only add non-null/non-empty fields
    if (teamId.isNotEmpty) data['teamId'] = teamId;
    if (sport.isNotEmpty) data['sport'] = sport;
    if (competition.isNotEmpty) data['competition'] = competition;
    if (opponentTeamName.isNotEmpty) {
      data['opponentTeamName'] = opponentTeamName;
    }
    if (assignPlayers.isNotEmpty) data['assignPlayers'] = assignPlayers;

    data['datetime'] = sessionDateTime.toIso8601String();

    // Only include meetAt if provided
    if (meetDateTime != null) data['meetAt'] = meetDateTime.toIso8601String();

    data['location'] = {'lat': 40.7128, 'lng': 120.456};

    if (locationName.isNotEmpty) data['locationName'] = locationName;
    if (note.isNotEmpty) data['note'] = note;

    data['isReminder'] = isReminder;

    return data;
  }

  /// Build training/recovery/gym session data
  static Map<String, dynamic> buildSessionData({
    required String teamId,
    required String type,
    required DateTime sessionDateTime,
    required int durationInMinutes,
    required List<String> assignPlayers,
    required String intensity,
    required String locationName,
    required String note,
    required bool isReminder,
    required bool isRepeat,
    List<DateTime>? repeatDates,
    String? subType,
  }) {
    final data = <String, dynamic>{};

    // Only add non-null/non-empty fields
    if (teamId.isNotEmpty) data['teamId'] = teamId;
    if (type.isNotEmpty) data['type'] = type;

    data['datetime'] = sessionDateTime.toIso8601String();
    data['durationInMinutes'] = durationInMinutes;

    if (assignPlayers.isNotEmpty) data['assignPlayers'] = assignPlayers;
    if (intensity.isNotEmpty) data['intensity'] = intensity;

    data['location'] = {'lat': 40.7128, 'lng': 120.456};

    if (locationName.isNotEmpty) data['locationName'] = locationName;
    if (note.isNotEmpty) data['note'] = note;

    data['isReminder'] = isReminder;
    data['isRepeat'] = isRepeat && (repeatDates?.isNotEmpty ?? false);

    // Add repeat dates if present
    if (isRepeat && (repeatDates?.isNotEmpty ?? false)) {
      data['repeatDates'] = repeatDates!
          .map(
            (date) => DateTime(
              date.year,
              date.month,
              date.day,
              DateTime.now().hour, // Use current time
              DateTime.now().minute,
            ).toUtc().toIso8601String(),
          )
          .toList();
    }

    // Add gym subtype if present
    if (subType != null && subType.isNotEmpty) {
      data['subType'] = subType;
    }

    return data;
  }

  /// Convert match data to FormData JSON string (for API compatibility)
  static String matchDataToFormDataJson(Map<String, dynamic> matchData) {
    return jsonEncode(matchData);
  }

  /// Convert session data to FormData JSON string
  static String sessionDataToFormDataJson(Map<String, dynamic> sessionData) {
    debugPrint('🔍 Session data before JSON encoding: $sessionData');
    final jsonString = jsonEncode(sessionData);
    debugPrint('📤 Session data JSON: $jsonString');
    return jsonString;
  }

  /// Get competition value from friendly name
  static String getCompetitionValue(String friendlyName) {
    return SessionFormConstants.competitionMap[friendlyName] ?? 'league';
  }
}
