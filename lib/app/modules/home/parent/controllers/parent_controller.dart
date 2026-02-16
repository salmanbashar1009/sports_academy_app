import 'package:bikelog_strive_app/app/data/models/add_new_session/upcoming_session_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_services/api_service.dart';

class ParentController extends GetxController {
  //TODO: Implement ParentController

  final count = 0.obs;

  /// Observable lists for parent sessions
  final upcomingSessions = <UpcomingSession>[].obs;
  final completedSessions = <UpcomingSession>[].obs;
  final gymSessions = <UpcomingSession>[].obs;
  final recoverySessions = <UpcomingSession>[].obs;

  /// Parent profile data
  final firstName = ''.obs;
  final lastName = ''.obs;
  final profileImageUrl = ''.obs;

  final storage = const FlutterSecureStorage();
  final ApiService _api = ApiService();

  @override
  void onInit() {
    super.onInit();
    // Load parent profile data from secure storage
    _loadParentProfileData();
    // Fetch all sessions from unified API (replaces 4 separate calls)
    fetchAllSessions();
  }

  /// =====================
  /// LOAD PARENT PROFILE
  /// =====================
  Future<void> _loadParentProfileData() async {
    try {
      final firstNameVal = await storage.read(key: 'firstName');
      final lastNameVal = await storage.read(key: 'lastName');
      final imageUrl = await storage.read(key: 'profileImageUrl');

      if (firstNameVal != null) firstName.value = firstNameVal;
      if (lastNameVal != null) lastName.value = lastNameVal;
      if (imageUrl != null) profileImageUrl.value = imageUrl;

      debugPrint(
        '📋 Loaded parent profile: ${firstName.value} ${lastName.value}',
      );

      // Notify GetBuilder to rebuild
      update();
    } catch (e) {
      debugPrint('❌ Error loading parent profile: $e');
    }
  }

  /// =====================
  /// FETCH ALL SESSIONS (UNIFIED)
  /// =====================
  /// This single API call replaces 4 separate calls:
  /// - fetchMatchSessions()
  /// - fetchGymSessions()
  /// - fetchRecoverySessions()
  /// It fetches all sessions and filters by type
  Future<void> fetchAllSessions() async {
    try {
      final teamId = await storage.read(key: 'teamId');

      if (teamId == null) {
        debugPrint('❌ Team ID not found');
        return;
      }

      debugPrint('📋 Fetching ALL sessions for team: $teamId');

      // Fetch from both endpoints
      final allSessionsResponse = await _api.get<Map<String, dynamic>>(
        path: '/allSessions/$teamId',
      );

      final matchSessionsResponse = await _api.get<Map<String, dynamic>>(
        path: '/matchSession/team/$teamId',
      );

      debugPrint('📥 All Sessions Response received');
      debugPrint('📥 Match Sessions Response received');

      final List<dynamic> allSessionsData = [];

      // Add general sessions
      if (allSessionsResponse != null && allSessionsResponse['data'] != null) {
        final data = allSessionsResponse['data'];
        if (data is List) {
          allSessionsData.addAll(data);
        } else {
          allSessionsData.add(data);
        }
      }

      // Add match sessions
      if (matchSessionsResponse != null &&
          matchSessionsResponse['data'] != null) {
        final data = matchSessionsResponse['data'];
        if (data is List) {
          allSessionsData.addAll(data);
        } else {
          allSessionsData.add(data);
        }
      }

      if (allSessionsData.isNotEmpty) {
        final now = DateTime.now();
        final upcomingList = <UpcomingSession>[];
        final completedList = <UpcomingSession>[];

        for (var sessionData in allSessionsData) {
          try {
            final sessionType =
                sessionData['type']?.toString().toLowerCase() ?? '';

            // Try multiple date field names
            final dateTimeStr =
                sessionData['dateTime'] ??
                sessionData['datetime'] ??
                sessionData['date'];

            final sessionDateTime = dateTimeStr != null
                ? DateTime.parse(dateTimeStr.toString())
                : DateTime.now();
            final isCompleted = sessionDateTime.isBefore(now);

            UpcomingSession? session;

            debugPrint(
              '🔍 Processing session type: $sessionType, dateTime: $sessionDateTime, isCompleted: $isCompleted',
            );

            // Parse based on session type
            if (sessionType.contains('match')) {
              session = UpcomingSession(
                id: sessionData['_id'] ?? sessionData['id'] ?? '',
                type: 'Match',
                dateTime: sessionDateTime,
                location:
                    sessionData['locationName'] ??
                    sessionData['location'] ??
                    'TBD',
                opponent:
                    sessionData['opponentTeamName'] ??
                    sessionData['opponent'] ??
                    'Opponent',
                competition: sessionData['competition'] ?? 'league',
                description:
                    sessionData['note'] ??
                    sessionData['description'] ??
                    'Match session',
                typeColor: Colors.red,
              );
              debugPrint('✅ Parsed Match session: ${session.id}');
            } else if (sessionType.contains('gym')) {
              List<String> exercises = [];
              if (sessionData['exercises'] != null &&
                  sessionData['exercises'] is List) {
                exercises = List<String>.from(
                  sessionData['exercises'].map((e) => e.toString()),
                );
              }

              session = UpcomingSession(
                id: sessionData['_id'] ?? sessionData['id'] ?? '',
                type: 'GYM',
                dateTime: sessionDateTime,
                location: sessionData['locationName'] ?? 'TBD',
                opponent: exercises.isNotEmpty
                    ? exercises.join(', ')
                    : 'Gym session',
                competition: 'gym',
                description: sessionData['note'] ?? 'Gym session',
                typeColor: Colors.blue,
              );
              debugPrint('✅ Parsed Gym session: ${session.id}');
            } else if (sessionType.contains('recovery')) {
              session = UpcomingSession(
                id: sessionData['_id'] ?? sessionData['id'] ?? '',
                type: 'Recovery',
                dateTime: sessionDateTime,
                location: sessionData['locationName'] ?? 'TBD',
                opponent: null,
                competition: 'recovery',
                description: sessionData['note'] ?? 'Recovery session',
                typeColor: Colors.green,
              );
              debugPrint('✅ Parsed Recovery session: ${session.id}');
            } else if (sessionType.contains('training')) {
              session = UpcomingSession(
                id: sessionData['_id'] ?? sessionData['id'] ?? '',
                type: 'Training',
                dateTime: sessionDateTime,
                location: sessionData['locationName'] ?? 'TBD',
                opponent: null,
                competition: 'training',
                description: sessionData['note'] ?? 'Training session',
                typeColor: Colors.orange,
              );
              debugPrint('✅ Parsed Training session: ${session.id}');
            } else if (sessionType.contains('personal')) {
              session = UpcomingSession(
                id: sessionData['_id'] ?? sessionData['id'] ?? '',
                type: 'Personal',
                dateTime: sessionDateTime,
                location: sessionData['locationName'] ?? 'TBD',
                opponent: null,
                competition: 'personal',
                description: sessionData['note'] ?? 'Personal session',
                typeColor: Colors.purple,
              );
              debugPrint('✅ Parsed Personal session: ${session.id}');
            } else {
              debugPrint('⚠️ Unknown session type: $sessionType');
            }

            // Filter into upcoming or completed
            if (session != null) {
              if (isCompleted) {
                completedList.add(session);
                debugPrint('➕ Added to completed: ${session.id}');
              } else {
                upcomingList.add(session);
                debugPrint('➕ Added to upcoming: ${session.id}');
              }
            } else {
              debugPrint('⚠️ Failed to parse session: ${sessionData['_id']}');
            }
          } catch (e) {
            debugPrint('❌ Error parsing individual session: $e');
          }
        }

        // Assign to observables
        upcomingSessions.assignAll(upcomingList);
        completedSessions.assignAll(completedList);
        gymSessions.clear();
        recoverySessions.clear();

        debugPrint(
          '✅ Loaded ${upcomingList.length} upcoming & ${completedList.length} completed sessions (1 API call)',
        );

        // Trigger UI rebuild
        update();
      } else {
        debugPrint('❌ No sessions data found');
      }
    } catch (e) {
      debugPrint('❌ Error fetching all sessions: $e');
    }
  }

  void increment() => count.value++;
}
