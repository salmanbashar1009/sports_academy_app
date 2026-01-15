import 'package:bikelog_strive_app/app/data/models/add_new_session/upcoming_session_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_services/api_service.dart';

class PlayerController extends GetxController {
  //TODO: Implement PlayerController

  final count = 0.obs;

  /// Observable lists for player sessions
  final upcomingSessions = <UpcomingSession>[].obs;
  final completedSessions = <UpcomingSession>[].obs;
  final gymSessions = <UpcomingSession>[].obs;
  final recoverySessions = <UpcomingSession>[].obs;

  /// Player profile data
  final firstName = ''.obs;
  final lastName = ''.obs;
  final profileImageUrl = ''.obs;

  final storage = const FlutterSecureStorage();
  final ApiService _api = ApiService();

  @override
  void onInit() {
    super.onInit();
    // Load player profile data from secure storage
    _loadPlayerProfileData();
    // Fetch all session types from API
    fetchMatchSessions();
    fetchGymSessions();
    fetchRecoverySessions();
  }

  /// =====================
  /// LOAD PLAYER PROFILE
  /// =====================
  Future<void> _loadPlayerProfileData() async {
    try {
      final firstNameVal = await storage.read(key: 'firstName');
      final lastNameVal = await storage.read(key: 'lastName');
      final imageUrl = await storage.read(key: 'profileImageUrl');

      if (firstNameVal != null) firstName.value = firstNameVal;
      if (lastNameVal != null) lastName.value = lastNameVal;
      if (imageUrl != null) profileImageUrl.value = imageUrl;

      debugPrint(
        '📋 Loaded player profile: ${firstName.value} ${lastName.value}',
      );

      // Notify GetBuilder to rebuild
      update();
    } catch (e) {
      debugPrint('❌ Error loading player profile: $e');
    }
  }

  /// =====================
  /// FETCH MATCH SESSIONS
  /// =====================
  Future<void> fetchMatchSessions() async {
    try {
      final teamId = await storage.read(key: 'teamId');

      if (teamId == null) {
        debugPrint('❌ Team ID not found');
        return;
      }

      debugPrint('🏟️ Fetching match sessions for team: $teamId');

      final response = await _api.get<Map<String, dynamic>>(
        path: '/matchSession/team/$teamId',
      );

      debugPrint('📥 Match Session Response received');

      if (response != null) {
        // Handle different response structures
        List<dynamic>? sessionsData;

        if (response['data'] != null) {
          sessionsData = response['data'] is List
              ? response['data'] as List<dynamic>
              : [response['data']];
        } else if (response is List) {
          sessionsData = response as List<dynamic>;
        } else {
          sessionsData = [response];
        }

        if (sessionsData.isNotEmpty) {
          final now = DateTime.now();
          final upcoming = <UpcomingSession>[];
          final completed = <UpcomingSession>[];

          for (var sessionData in sessionsData) {
            debugPrint('📊 Session Data Keys: ${(sessionData as Map).keys}');
            debugPrint('📊 Session Data _id: ${sessionData['_id']}');
            debugPrint('📊 Session Data id: ${sessionData['id']}');

            final session = UpcomingSession(
              id: sessionData['_id'] ?? sessionData['id'] ?? '',
              type: 'Match',
              dateTime: sessionData['dateTime'] != null
                  ? DateTime.parse(sessionData['dateTime'])
                  : DateTime.now(),
              location: sessionData['locationName'] ?? 'TBD',
              opponent: sessionData['opponentTeamName'] ?? 'Opponent',
              competition: sessionData['competition'] ?? 'league',
              description: sessionData['note'] ?? 'Match session',
              typeColor: Colors.red,
            );

            debugPrint('✅ Created session with ID: "${session.id}"');

            if (session.dateTime.isBefore(now)) {
              completed.add(session);
            } else {
              upcoming.add(session);
            }
          }

          upcomingSessions.assignAll(upcoming);
          completedSessions.assignAll(completed);
          debugPrint(
            '✅ Loaded ${upcoming.length} upcoming & ${completed.length} completed match sessions',
          );
        }
      }
    } catch (e) {
      debugPrint('❌ Error fetching match sessions: $e');
    }
  }

  /// =====================
  /// FETCH GYM SESSIONS
  /// =====================
  Future<void> fetchGymSessions() async {
    try {
      final teamId = await storage.read(key: 'teamId');

      if (teamId == null) {
        debugPrint('❌ Team ID not found');
        return;
      }

      debugPrint('🏋️ Fetching gym sessions for team: $teamId');

      final response = await _api.get<Map<String, dynamic>>(
        path: '/gymSession/byTeamId/$teamId',
      );

      debugPrint('📥 Gym Session Response received');

      if (response != null) {
        // Handle different response structures
        List<dynamic>? sessionsData;

        if (response['data'] != null) {
          sessionsData = response['data'] is List
              ? response['data'] as List<dynamic>
              : [response['data']];
        } else if (response is List) {
          sessionsData = response as List<dynamic>;
        } else {
          sessionsData = [response];
        }

        if (sessionsData.isNotEmpty) {
          final loadedSessions = sessionsData.map((sessionData) {
            // Parse exercises array if available
            List<String> exercises = [];
            if (sessionData['exercises'] != null) {
              if (sessionData['exercises'] is List) {
                exercises = List<String>.from(
                  sessionData['exercises'].map((e) => e.toString()),
                );
              }
            }

            return UpcomingSession(
              id: sessionData['_id'] ?? sessionData['id'] ?? '',
              type: 'GYM',
              dateTime: sessionData['dateTime'] != null
                  ? DateTime.parse(sessionData['dateTime'])
                  : DateTime.now(),
              location: sessionData['locationName'] ?? 'TBD',
              opponent: exercises.isNotEmpty
                  ? exercises.join(', ')
                  : 'Gym session',
              competition: 'gym',
              description: sessionData['note'] ?? 'Gym session',
              typeColor: Colors.blue,
            );
          }).toList();

          gymSessions.assignAll(loadedSessions);
          debugPrint('✅ Loaded ${loadedSessions.length} gym sessions');
        }
      }
    } catch (e) {
      debugPrint('❌ Error fetching gym sessions: $e');
    }
  }

  /// =====================
  /// FETCH RECOVERY SESSIONS
  /// =====================
  Future<void> fetchRecoverySessions() async {
    try {
      final teamId = await storage.read(key: 'teamId');

      if (teamId == null) {
        debugPrint('❌ Team ID not found');
        return;
      }

      debugPrint('🏥 Fetching recovery sessions for team: $teamId');

      final response = await _api.get<Map<String, dynamic>>(
        path: '/recoverySession/team/$teamId',
      );

      debugPrint('📥 Recovery Session Response received');

      if (response != null) {
        // Handle different response structures
        List<dynamic>? sessionsData;

        if (response['data'] != null) {
          sessionsData = response['data'] is List
              ? response['data'] as List<dynamic>
              : [response['data']];
        } else if (response is List) {
          sessionsData = response as List<dynamic>;
        } else {
          sessionsData = [response];
        }

        if (sessionsData.isNotEmpty) {
          final loadedSessions = sessionsData.map((sessionData) {
            return UpcomingSession(
              id: sessionData['_id'] ?? sessionData['id'] ?? '',
              type: 'Recovery',
              dateTime: sessionData['dateTime'] != null
                  ? DateTime.parse(sessionData['dateTime'])
                  : DateTime.now(),
              location: sessionData['locationName'] ?? 'TBD',
              opponent: null,
              competition: 'recovery',
              description: sessionData['note'] ?? 'Recovery session',
              typeColor: Colors.green,
            );
          }).toList();

          recoverySessions.assignAll(loadedSessions);
          debugPrint('✅ Loaded ${loadedSessions.length} recovery sessions');
        }
      }
    } catch (e) {
      debugPrint('❌ Error fetching recovery sessions: $e');
    }
  }

  void increment() => count.value++;
}
