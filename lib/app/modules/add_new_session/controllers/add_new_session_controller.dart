import 'package:bikelog_strive_app/app/core/services/api_services/api_service.dart';
import 'package:bikelog_strive_app/app/data/models/add_new_session/upcoming_session_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

import '../../session_form/controllers/session_form_controller.dart';

class AddNewSessionController extends SessionFormController {
  var sessions = <UpcomingSession>[].obs;
  var isLoadingSessions = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadSessions();
  }

  Future<void> loadSessions() async {
    try {
      isLoadingSessions.value = true;

      final storage = const FlutterSecureStorage();
      final token = await storage.read(key: 'accessToken');
      final teamId = await storage.read(key: 'teamId');

      if (token == null || teamId == null) {
        debugPrint('Missing token or teamId');
        // Fallback to empty or demo data
        sessions.value = [];
        return;
      }

      debugPrint('🚀 Fetching sessions for team: $teamId');

      final response = await ApiService().get<Map<String, dynamic>>(
        path: '/matchSession/team/$teamId',
      );

      if (response != null && response['data'] != null) {
        final List<dynamic> sessionsData = response['data'] is List
            ? response['data'] as List<dynamic>
            : [response['data']];

        final loadedSessions = sessionsData.map((sessionData) {
          return UpcomingSession(
            id: sessionData['_id'] ?? sessionData['id'] ?? '',
            type: _getSessionType(
              sessionData['sport'],
              sessionData['competition'],
            ),
            repeatInfo: null,
            dateTime: _parseDateTime(sessionData['dateTime']),
            location: sessionData['locationName'] ?? 'Unknown Location',
            intensity: null,
            opponent: sessionData['opponentTeamName'],
            competition: sessionData['competition'],
            description: sessionData['note'] ?? 'No description',
            typeColor: _getTypeColor(
              sessionData['sport'],
              sessionData['competition'],
            ),
          );
        }).toList();

        sessions.assignAll(loadedSessions);
        debugPrint('✅ Loaded ${loadedSessions.length} sessions');
      }
    } catch (e) {
      debugPrint('❌ Error loading sessions: $e');
      sessions.value = [];
    } finally {
      isLoadingSessions.value = false;
    }
  }

  String _getSessionType(String? sport, String? competition) {
    if (competition != null && competition.isNotEmpty) {
      return 'Match';
    }
    if (sport == 'gym' || sport == 'GYM') {
      return 'GYM';
    }
    return 'Training';
  }

  Color _getTypeColor(String? sport, String? competition) {
    if (competition != null && competition.isNotEmpty) {
      return const Color(0xFFDCFCE7); // Green for matches
    }
    if (sport == 'gym' || sport == 'GYM') {
      return const Color(0xFFFFEBCC); // Orange for gym
    }
    return const Color(0xFFDBEAFE); // Blue for training
  }

  DateTime _parseDateTime(dynamic dateTimeValue) {
    if (dateTimeValue == null) return DateTime.now();

    if (dateTimeValue is String) {
      try {
        return DateTime.parse(dateTimeValue);
      } catch (e) {
        debugPrint('Error parsing dateTime: $e');
        return DateTime.now();
      }
    }

    return DateTime.now();
  }

  void editSession(String id) {
    Get.snackbar(
      'Edit Session',
      'Editing session: $id',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.blue.shade100,
      duration: const Duration(seconds: 2),
    );
  }

  void deleteSession(String id) {
    Get.defaultDialog(
      title: 'Delete Session',
      middleText: 'Are you sure you want to delete this session?',
      textConfirm: 'Delete',
      textCancel: 'Cancel',
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      cancelTextColor: Colors.grey.shade700,
      onConfirm: () {
        sessions.removeWhere((session) => session.id == id);
        Get.back();
        Get.snackbar(
          'Deleted',
          'Session has been deleted',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade100,
          duration: const Duration(seconds: 2),
        );
      },
    );
  }

  /// file picker method
}
