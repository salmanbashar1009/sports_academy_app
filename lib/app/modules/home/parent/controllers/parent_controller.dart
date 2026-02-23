import 'package:bikelog_strive_app/app/data/models/add_new_session/upcoming_session_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_services/api_service.dart';
import '../../../../core/urls/urls.dart';

enum ParentSessionTab { upcoming, completed }

class ParentController extends GetxController {
  // Tab state for sessions
  final selectedTab = ParentSessionTab.upcoming.obs;

  void setSelectedTab(ParentSessionTab tab) {
    selectedTab.value = tab;
    update();
  }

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

      final userId = await storage.read(key: 'userId');
      final role = await storage.read(key: 'role');
      final playerIdValue = await storage.read(key: 'playerId');

      final parentId = (role == 'parent') ? (userId ?? playerIdValue) : userId;

      if (parentId == null) {
        debugPrint('❌ Parent ID not found for parent-view matches');
        // If teamId is present, we might want to continue for general sessions,
        // but for parent match API we need an ID.
      }

      debugPrint('📋 Fetching ALL sessions for userId: $userId');

      // 1. Fetch sessions (training, gym, recovery, etc.)
      final allSessionsResponse = await _api.get<Map<String, dynamic>>(
        path: (role == 'parent' && parentId != null)
            ? Urls.getUpcomingCompletedSessions(parentId)
            : '/allSessions/$teamId',
      );

      // 2. Fetch matches
      final matchSessionsResponse = await _api.get<Map<String, dynamic>>(
        path: parentId != null
            ? Urls.getUpcomingMatches(parentId)
            : '/matchSession/team/$teamId',
      );

      debugPrint(
        '📥 All Sessions Response: ${allSessionsResponse != null ? '✅' : '❌'}',
      );
      debugPrint(
        '📥 Match Sessions Response: ${matchSessionsResponse != null ? '✅' : '❌'}',
      );

      final List<dynamic> allSessionsData = [];

      // Add general sessions
      if (allSessionsResponse != null && allSessionsResponse['data'] != null) {
        final data = allSessionsResponse['data'];
        if (role == 'parent') {
          // Parent API structure: data is already the list of sessions
          if (data is List) allSessionsData.addAll(data);
        } else {
          if (data is List) {
            allSessionsData.addAll(data);
          } else {
            allSessionsData.add(data);
          }
        }
      }

      // Add match sessions
      if (matchSessionsResponse != null &&
          matchSessionsResponse['data'] != null) {
        final data = matchSessionsResponse['data'];
        if (role == 'parent') {
          // Match API structure for parents: data['data']
          if (data is Map && data['data'] is List) {
            allSessionsData.addAll(data['data']);
          } else if (data is List) {
            allSessionsData.addAll(data);
          }
        } else {
          if (data is List) {
            allSessionsData.addAll(data);
          } else {
            allSessionsData.add(data);
          }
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
