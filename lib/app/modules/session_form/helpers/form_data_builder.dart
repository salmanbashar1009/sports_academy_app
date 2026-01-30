import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:bikelog_strive_app/app/modules/session_form/constants/session_form_constants.dart';

/// Helper to build FormData for different session types
class FormDataBuilder {
  /// Build base FormData with common fields
  static FormData buildBaseFormData({
    required String teamId,
    required DateTime dateTime,
    required String locationName,
    required String note,
  }) {
    return FormData.fromMap({
      'teamId': teamId,
      'dateTime': dateTime.toUtc().toIso8601String(),
      if (locationName.isNotEmpty) 'locationName': locationName,
      if (note.isNotEmpty) 'note': note,
      'location': jsonEncode({
        'lat': SessionFormConstants.defaultLat,
        'lng': SessionFormConstants.defaultLng,
      }),
    });
  }

  /// Add coach ID to FormData
  static void addCoachId(FormData formData, String coachId) {
    formData.fields.add(MapEntry('coachId', coachId));
  }

  /// Add intensity to FormData
  static void addIntensity(FormData formData, String intensity) {
    String intensityValue = intensity.trim().toLowerCase();
    if (intensityValue == 'selected intensity (optional)' ||
        intensityValue.isEmpty) {
      intensityValue = SessionFormConstants.defaultIntensity;
    }
    formData.fields.add(MapEntry('intensity', intensityValue));
  }

  /// Add repeat session flag to FormData
  static void addRepeatSession(FormData formData, bool isRepeat) {
    formData.fields.add(MapEntry('isRepeatSession', isRepeat.toString()));
  }

  /// Add players to FormData (gym session)
  static void addAssignedPlayers(FormData formData, List<String> playerIds) {
    formData.fields.add(MapEntry('assignedPlayers', jsonEncode(playerIds)));
  }

  /// Add exercises to FormData (gym session)
  static void addExercises(FormData formData, List<String> exercises) {
    formData.fields.add(MapEntry('exercises', jsonEncode(exercises)));
  }

  /// Add tagged player to FormData (gym session)
  static void addTaggedPlayer(FormData formData, String playerId) {
    if (playerId.isNotEmpty) {
      formData.fields.add(MapEntry('taggedPlayer', playerId));
    }
  }

  /// Add match-specific fields to FormData
  static void addMatchFields(
    FormData formData, {
    required String sport,
    required String competition,
    required String opponentTeamName,
  }) {
    formData.fields.addAll([
      MapEntry('sport', sport),
      MapEntry('competition', competition),
      MapEntry('opponentTeamName', opponentTeamName),
    ]);
  }

  /// Add media files to FormData
  static Future<void> addMediaFiles(
    FormData formData,
    List<XFile> mediaFiles, {
    String mediaKey = 'media',
  }) async {
    for (var mediaFile in mediaFiles) {
      formData.files.add(
        MapEntry(
          mediaKey,
          await MultipartFile.fromFile(
            mediaFile.path,
            filename: mediaFile.name,
          ),
        ),
      );
    }
  }

  /// Get session endpoint path
  static String getSessionEndpoint(String sessionType) {
    switch (sessionType.toLowerCase()) {
      case 'match':
        return '/matchSession';
      case 'gym':
      case 'strength & conditioning':
        return '/gymSession';
      case 'recovery':
        return '/recoverySession';
      case 'training':
      default:
        return '/trainingSession';
    }
  }

  /// Convert competition display name to API format
  static String mapCompetitionValue(String competition) {
    return SessionFormConstants.competitionMap[competition] ??
        competition.toLowerCase();
  }

  /// Debug print FormData contents
  static void debugPrintFormData(FormData formData) {
    debugPrint('📦 --- REQUEST PAYLOAD ---');
    for (var f in formData.fields) {
      debugPrint('   [${f.key}]: ${f.value}');
    }
    debugPrint('📦 FormData Files:');
    if (formData.files.isEmpty) {
      debugPrint('   (No files attached)');
    } else {
      for (var f in formData.files) {
        debugPrint('   [${f.key}]: FILENAME=${f.value.filename}');
      }
    }
    debugPrint('---------------------------');
  }
}
