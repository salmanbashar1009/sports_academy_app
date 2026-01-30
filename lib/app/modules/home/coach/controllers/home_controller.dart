import 'package:bikelog_strive_app/app/core/constants/app_images.dart';
import 'package:bikelog_strive_app/app/data/models/home/approval_model.dart';
import 'package:bikelog_strive_app/app/data/models/add_new_session/upcoming_session_model.dart';
import 'package:bikelog_strive_app/app/data/models/home/attendance_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/services/api_services/api_service.dart';
import '../../../team/team_player_&_profile/modules/data/models/team_response_model.dart';
import '../../../../data/models/home/player_model.dart';
import '../../../../data/models/home/session_model.dart';
import '../../../../routes/app_pages.dart';

class HomeController extends GetxController {
  //TODO: Implement HomeController
  var sessions = <Session>[].obs;
  var upcomingSessions = <UpcomingSession>[].obs;
  var gymSessions = <UpcomingSession>[].obs;
  var recoverySessions = <UpcomingSession>[].obs;
  var teamMembers = <TeamMember>[].obs;
  var attendanceData = Rx<AttendanceData?>(null);
  var isAttendanceLoading = false.obs;
  final storage = const FlutterSecureStorage();
  final ApiService _api = ApiService();

  @override
  void onInit() {
    super.onInit();
    _loadDummyData();
    _loadDummyApprovals();
    fetchTeamMembers();
    fetchMatchSessions();
    fetchGymSessions();
    fetchRecoverySessions();
    fetchAttendanceData();
  }

  Future<void> fetchTeamMembers() async {
    try {
      String? myCreatedTeamsString = await storage.read(key: "myCreatedTeams");
      debugPrint("📋 Fetching team members for teams: $myCreatedTeamsString");

      if (myCreatedTeamsString != null && myCreatedTeamsString.isNotEmpty) {
        List<dynamic> teamIds = jsonDecode(myCreatedTeamsString);

        if (teamIds.isNotEmpty) {
          String teamId = teamIds[0];
          debugPrint("👥 Fetching team members for team ID: $teamId");

          final response = await _api.get<Map<String, dynamic>>(
            path: "/team/$teamId",
          );

          debugPrint("📥 Team members API response received");

          if (response != null) {
            Map<String, dynamic> responseData = response;
            if (response.containsKey('data') &&
                response['data'] is Map<String, dynamic>) {
              responseData = response['data'];
              debugPrint("✅ Extracted data from response wrapper");
            }
            final teamResponse = TeamResponse.fromJson(responseData);
            teamMembers.assignAll(teamResponse.teamMembers);
            debugPrint("✅ Loaded ${teamMembers.length} team members from API");

            // Map TeamMember to Player model for UI compatibility
            final mappedPlayers = teamMembers
                .map(
                  (member) => Player(
                    id: member.id,
                    name:
                        member.firstName +
                        (member.lastName.isNotEmpty
                            ? " ${member.lastName}"
                            : ""),
                    position:
                        "Player", // Default as position missing in API response sample
                    attendance: member.attendance.toDouble(),
                  ),
                )
                .toList();

            debugPrint(
              "🎯 Mapped ${mappedPlayers.length} players to Player model",
            );
            if (mappedPlayers.isNotEmpty) {
              debugPrint(
                "👤 Sample player: ${mappedPlayers[0].name} - Attendance: ${mappedPlayers[0].attendance}%",
              );
            }

            players.assignAll(mappedPlayers);
            debugPrint("✅ Updated players list with ${players.length} players");
          } else {
            debugPrint("❌ API response is null");
          }
        } else {
          debugPrint("❌ Team IDs list is empty");
        }
      } else {
        debugPrint("❌ Team ID not found in storage");
      }
    } catch (e) {
      debugPrint("❌ Error fetching team members: $e");
    }
  }

  void _loadDummyData() {
    sessions.assignAll([
      Session(
        type: "Training",
        dateTime: 'Thu, May 9 • 7:00 AM',
        location: "Main Field",
        coach: "Sarah Johnson",
      ),
      Session(
        type: "Match",
        dateTime: 'Thu, May 9 • 7:00 AM',
        location: "Stadium A",
        coach: "Mike Roberts",
      ),
      Session(
        type: "Match vs Rebels",
        dateTime: 'Thu, May 9 • 7:00 AM',
        location: "Stadium A",
        coach: "Mike Roberts",
        opponent: "Rebels",
      ),
      Session(
        type: "Personal",
        dateTime: 'Thu, May • 9 7:00 AM',
        location: "GymX",
        coach: "Mike Roberts",
      ),
    ]);
  }

  /// Approval section
  var approvals = <Approval>[].obs;
  var pendingCount = 0.obs;

  void _loadDummyApprovals() {
    approvals.assignAll([
      Approval(
        imagePath: AppImages.onboardingFourth,
        name: 'Alice Johnson',
        email: 'alice@example.com',
        role: 'Player',
      ),
      Approval(
        imagePath: AppImages.onboardingFourth,
        name: 'John Doe',
        email: 'jonh@example.com',
        role: 'Player',
      ),
      Approval(
        imagePath: AppImages.onboardingFourth,
        name: 'Emma Wilson',
        email: 'emma@example.com',
        role: 'Player',
      ),
      Approval(
        imagePath: AppImages.onboardingFourth,
        name: 'Neymar Jr.',
        email: 'neymar@example.com',
        role: 'Player',
      ),
      Approval(
        imagePath: AppImages.onboardingFourth,
        name: 'Christiano Ronaldo',
        email: 'ronaldo@example.com',
        role: 'Player',
      ),
      Approval(
        imagePath: AppImages.onboardingFourth,
        name: 'Lionel Messi',
        email: 'messi@example.com',
        role: 'Player',
      ),
    ]);
    pendingCount.value = approvals.length;
  }

  void approveItem(int index) {
    approvals.removeAt(index);
    pendingCount.value = approvals.length;
    Get.snackbar(
      'Success',
      'Approval granted',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void rejectItem(int index) {
    approvals.removeAt(index);
    pendingCount.value = approvals.length;
    Get.snackbar(
      'Success',
      'Approval rejected',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  /// Position dropdown controller
  final positionController = TextEditingController();
  final RxString selectedPosition = 'All Positions'.obs;
  final List<String> positions = [
    'All Positions',
    'Forward',
    'Midfielder',
    'Defender',
    'Goalkeeper',
  ];

  var players = <Player>[].obs;

  void editPlayer(int index) {
    // Simulate edit action (e.g., navigate to edit screen)
    Get.snackbar("Edit", "Editing ${players[index].name} at index $index");
  }

  void editSession(UpcomingSession session) {
    // Navigate to edit session with session ID and type
    Get.toNamed(
      Routes.editSession,
      arguments: {
        'sessionId': session.id,
        'sessionType': session.type, // Match, GYM, Recovery, Training
      },
    );
  }

  void cancelSession(int index, UpcomingSession session) async {
    // Show confirmation dialog
    Get.defaultDialog(
      title: 'Cancel Session',
      middleText:
          'Are you sure you want to delete this ${session.type} session?',
      textCancel: 'No',
      textConfirm: 'Yes, Delete',
      confirmTextColor: Colors.white,
      onConfirm: () async {
        Get.back(); // Close dialog
        _deleteSession(index, session);
      },
    );
  }

  Future<void> _deleteSession(int index, UpcomingSession session) async {
    try {
      debugPrint('🗑️ Deleting ${session.type} session: ${session.id}');

      // Build the correct endpoint based on session type
      String endpoint = '';
      switch (session.type.toLowerCase()) {
        case 'match':
          endpoint = '/matchSession/${session.id}';
          break;
        case 'training':
          endpoint = '/trainingSession/${session.id}';
          break;
        case 'gym':
          endpoint = '/gymSession/${session.id}';
          break;
        case 'recovery':
          endpoint = '/recoverySession/${session.id}';
          break;
        default:
          debugPrint('❌ Unknown session type: ${session.type}');
          Get.snackbar('Error', 'Unknown session type');
          return;
      }

      // Make the DELETE request
      final response = await _api.delete<Map<String, dynamic>>(path: endpoint);

      debugPrint('📥 Delete response: $response');

      if (response != null && response['success'] == true) {
        debugPrint('✅ Session deleted successfully');

        // Remove from the appropriate list by ID instead of index
        if (session.type.toLowerCase() == 'match') {
          upcomingSessions.removeWhere((s) => s.id == session.id);
        } else if (session.type.toLowerCase() == 'training') {
          upcomingSessions.removeWhere((s) => s.id == session.id);
        } else if (session.type.toLowerCase() == 'gym') {
          gymSessions.removeWhere((s) => s.id == session.id);
        } else if (session.type.toLowerCase() == 'recovery') {
          recoverySessions.removeWhere((s) => s.id == session.id);
        }

        Get.snackbar(
          'Success',
          '${session.type} session deleted successfully',
          backgroundColor: Colors.green.shade100,
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        debugPrint(
          '❌ Failed to delete session: ${response?['message'] ?? 'Unknown error'}',
        );
        Get.snackbar(
          'Error',
          'Failed to delete session',
          backgroundColor: Colors.red.shade100,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      debugPrint('❌ Error deleting session: $e');
      Get.snackbar(
        'Error',
        'Error deleting session: $e',
        backgroundColor: Colors.red.shade100,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void viewSession(UpcomingSession session) {
    // Navigate to session details with session ID and type
    Get.toNamed(
      Routes.sessionDetails,
      arguments: {
        'sessionId': session.id,
        'sessionType': session.type, // Match, GYM, Recovery, Training
      },
    );
  }

  /// player session controller

  final isLoading = false.obs;
  final selectedAttendance = 'Mark as Attendance'.obs;

  void onViewPressed() {
    Get.snackbar(
      'View',
      'Opening training session details...',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void onAttendancePressed() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildAttendanceOption('Mark as Present'),
            _buildAttendanceOption('Mark as Absent'),
            _buildAttendanceOption('Mark as Late'),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Get.back(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[300],
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.black87),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceOption(String option) {
    return InkWell(
      onTap: () {
        selectedAttendance.value = option;
        Get.back();
        Get.snackbar(
          'Attendance',
          '$option selected',
          snackPosition: SnackPosition.BOTTOM,
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 15),
        child: Text(
          option,
          style: const TextStyle(fontSize: 16),
          textAlign: TextAlign.center,
        ),
      ),
    );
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
        path: '/matchSession?teamId=$teamId',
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
          final loadedSessions = sessionsData.map((sessionData) {
            return UpcomingSession(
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
          }).toList();

          upcomingSessions.assignAll(loadedSessions);
          debugPrint('✅ Loaded ${loadedSessions.length} match sessions');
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
        path: '/gymSession?teamId=$teamId',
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
        path: '/recoverySession?teamId=$teamId',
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

  Future<void> fetchAttendanceData() async {
    try {
      isAttendanceLoading.value = true;
      String? myCreatedTeamsString = await storage.read(key: "myCreatedTeams");

      if (myCreatedTeamsString != null && myCreatedTeamsString.isNotEmpty) {
        List<dynamic> teamIds = jsonDecode(myCreatedTeamsString);

        if (teamIds.isNotEmpty) {
          String teamId = teamIds[0];

          final response = await _api.get<Map<String, dynamic>>(
            path: "/analytics/team/$teamId/attendance",
          );

          debugPrint('📊 Raw attendance response: $response');

          if (response != null) {
            // Check if response has 'data' wrapper
            Map<String, dynamic> dataToProcess;
            if (response.containsKey('data') && response['data'] is Map) {
              dataToProcess = response['data'];
            } else {
              dataToProcess = response;
            }

            final attendanceData_ = AttendanceData.fromJson(dataToProcess);
            attendanceData.value = attendanceData_;

            debugPrint('✅ Loaded attendance data for team: $teamId');
            debugPrint('📊 Match avg: ${attendanceData_.matchAverage}');
            debugPrint('📊 Training avg: ${attendanceData_.trainingAverage}');
            debugPrint('📊 Overall avg: ${attendanceData_.overallAverage}');
          }
        }
      }
    } catch (e) {
      debugPrint('❌ Error fetching attendance data: $e');
    } finally {
      isAttendanceLoading.value = false;
    }
  }
}
