import 'dart:convert';
import 'package:bikelog_strive_app/app/modules/session_form/constants/session_form_constants.dart';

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
    required DateTime meetDateTime,
    required String locationName,
    required String note,
    required bool isReminder,
  }) {
    return {
      'teamId': teamId,
      'sport': sport,
      'competition': competition,
      'opponentTeamName': opponentTeamName,
      'assignPlayers': assignPlayers,
      'datetime': sessionDateTime.toIso8601String(),
      'meetAt': meetDateTime.toIso8601String(),
      'location': {'lat': 40.7128, 'lng': 120.456},
      'locationName': locationName,
      'note': note,
      'isReminder': isReminder,
    };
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
    final data = {
      'teamId': teamId,
      'type': type,
      'datetime': sessionDateTime.toIso8601String(),
      'durationInMinutes': durationInMinutes,
      'assignPlayers': assignPlayers,
      'intensity': intensity,
      'location': {'lat': 40.7128, 'lng': 120.456},
      'locationName': locationName,
      'note': note,
      'isReminder': isReminder,
      'isRepeat': isRepeat && (repeatDates?.isNotEmpty ?? false),
    };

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
    return jsonEncode(sessionData);
  }

  /// Get competition value from friendly name
  static String getCompetitionValue(String friendlyName) {
    return SessionFormConstants.competitionMap[friendlyName] ?? 'league';
  }
}
