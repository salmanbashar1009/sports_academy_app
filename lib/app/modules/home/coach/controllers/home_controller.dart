import 'package:bikelog_strive_app/app/data/models/home/approval_model.dart';
import 'package:bikelog_strive_app/app/data/models/add_new_session/upcoming_session_model.dart';
import 'package:bikelog_strive_app/app/data/models/home/attendance_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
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
  var completedSessions =
      <UpcomingSession>[].obs; // Added for completed matches
  var gymSessions = <UpcomingSession>[].obs;
  var recoverySessions = <UpcomingSession>[].obs;
  var trainingSessions = <UpcomingSession>[].obs;
  var teamMembers = <TeamMember>[].obs;
  var attendanceData = Rx<AttendanceData?>(null);
  var isAttendanceLoading = false.obs;
  final storage = const FlutterSecureStorage();
  final ApiService _api = ApiService();

  @override
  void onInit() {
    super.onInit();
    // _loadDummyData();
    // _loadDummyApprovals();
    fetchTeamMembers();
    fetchMatchSessions();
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

            // Get only approved members
            final approvedMembers = teamResponse.members
                .where((member) => member.status == 'approved')
                .toList();

            teamMembers.assignAll(approvedMembers);
            debugPrint("✅ Loaded ${teamMembers.length} team members from API");

            // Map TeamMember to Player model for UI compatibility
            final mappedPlayers = teamMembers
                .map(
                  (member) => Player(
                    id: member.userId,
                    name: member.fullName,
                    position: member.role.toUpperCase(),
                    attendance: 0.0,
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

  // void _loadDummyData() {
  //   sessions.assignAll([
  //     Session(
  //       type: "Training",
  //       dateTime: 'Thu, May 9 • 7:00 AM',
  //       location: "Main Field",
  //       coach: "Sarah Johnson",
  //     ),
  //     Session(
  //       type: "Match",
  //       dateTime: 'Thu, May 9 • 7:00 AM',
  //       location: "Stadium A",
  //       coach: "Mike Roberts",
  //     ),
  //     Session(
  //       type: "Match vs Rebels",
  //       dateTime: 'Thu, May 9 • 7:00 AM',
  //       location: "Stadium A",
  //       coach: "Mike Roberts",
  //       opponent: "Rebels",
  //     ),
  //     Session(
  //       type: "Personal",
  //       dateTime: 'Thu, May • 9 7:00 AM',
  //       location: "GymX",
  //       coach: "Mike Roberts",
  //     ),
  //   ]);
  // }

  /// Approval section
  var approvals = <Approval>[].obs;
  var pendingCount = 0.obs;

  // void _loadDummyApprovals() {
  //   approvals.assignAll([
  //     Approval(
  //       imagePath: AppImages.onboardingFourth,
  //       name: 'Alice Johnson',
  //       email: 'alice@example.com',
  //       role: 'Player',
  //     ),
  //     Approval(
  //       imagePath: AppImages.onboardingFourth,
  //       name: 'John Doe',
  //       email: 'jonh@example.com',
  //       role: 'Player',
  //     ),
  //     Approval(
  //       imagePath: AppImages.onboardingFourth,
  //       name: 'Emma Wilson',
  //       email: 'emma@example.com',
  //       role: 'Player',
  //     ),
  //     Approval(
  //       imagePath: AppImages.onboardingFourth,
  //       name: 'Neymar Jr.',
  //       email: 'neymar@example.com',
  //       role: 'Player',
  //     ),
  //     Approval(
  //       imagePath: AppImages.onboardingFourth,
  //       name: 'Christiano Ronaldo',
  //       email: 'ronaldo@example.com',
  //       role: 'Player',
  //     ),
  //     Approval(
  //       imagePath: AppImages.onboardingFourth,
  //       name: 'Lionel Messi',
  //       email: 'messi@example.com',
  //       role: 'Player',
  //     ),
  //   ]);
  //   pendingCount.value = approvals.length;
  // }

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
    // Navigate to create session form with session data for editing
    Get.toNamed(
      Routes.addNewSession,
      arguments: {
        'sessionId': session.id,
        'sessionType': session.type, // Match, GYM, Recovery, Training
        'isEditing': true,
        'sessionData': session,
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

      // Make the DELETE request to the unified sessions endpoint
      final endpoint = '/sessions/${session.id}';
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

        // Refresh the sessions list to ensure UI is fully synchronized
        debugPrint('🔄 Refreshing sessions list after deletion...');
        await Future.delayed(const Duration(milliseconds: 300));
        await fetchMatchSessions();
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
    debugPrint('[Navigation] viewSession called');
    debugPrint('[Navigation] Session ID: ${session.id}');
    debugPrint('[Navigation] Session Type: ${session.type}');
    debugPrint('[Navigation] Session Location: ${session.location}');
    debugPrint('[Navigation] Session DateTime: ${session.dateTime}');

    if (session.id.isEmpty) {
      debugPrint('[Navigation] ❌ ERROR: Session ID is empty!');
      Get.snackbar(
        'Error',
        'Session ID is empty. Cannot load session details.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
      );
      return;
    }

    debugPrint('[Navigation] Navigating to session details...');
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
  /// FETCH TEAM SESSIONS (UNIFIED)
  /// =====================
  /// =====================
  /// FETCH MATCH SESSIONS
  /// =====================
  Future<void> fetchMatchSessions() async {
    try {
      isLoading.value = true;

      // Get teamId: check direct 'teamId' key first, fallback to 'myCreatedTeams'
      String? teamId = await storage.read(key: "teamId");

      if (teamId == null || teamId.isEmpty) {
        String? myCreatedTeamsString = await storage.read(
          key: "myCreatedTeams",
        );
        if (myCreatedTeamsString != null && myCreatedTeamsString.isNotEmpty) {
          try {
            List<dynamic> teamIds = jsonDecode(myCreatedTeamsString);
            if (teamIds.isNotEmpty) {
              teamId = teamIds[0];
            }
          } catch (e) {
            debugPrint('❌ Error parsing teamIds: $e');
          }
        }
      }

      if (teamId == null || teamId.isEmpty) {
        debugPrint('❌ Team ID not found in storage');
        isLoading.value = false;
        return;
      }

      debugPrint('📡 Fetching sessions for: $teamId');

      final response = await _api.get<Map<String, dynamic>>(
        path: '/sessions/team/$teamId',
      );

      if (response != null && response['data'] != null) {
        final List<dynamic> sessionsData = response['data'] is List
            ? response['data']
            : [response['data']];

        debugPrint('📦 Raw Sessions Data: ${jsonEncode(sessionsData)}');
        debugPrint('🔍 Parsing sessions for Team ID: $teamId');

        final List<UpcomingSession> allSessions = [];

        for (var data in sessionsData) {
          String? dateStr = data['datetime'];
          DateTime? sessionDate;

          if (dateStr != null) {
            sessionDate = DateTime.tryParse(dateStr);
          }

          if (sessionDate != null) {
            final sessionType =
                (data['type'] as String?)?.toUpperCase() ?? 'SESSION';
            allSessions.add(
              UpcomingSession(
                id: data['_id'] ?? data['id'] ?? '',
                type: sessionType,
                dateTime: sessionDate,
                location: data['locationName'] ?? 'TBD',
                description: data['note'] ?? '',
                typeColor: _getColorForType(sessionType),
                intensity: data['intensity'] ?? '',
              ),
            );
          }
        }

        // Split into Upcoming and Completed
        final now = DateTime.now();
        final upcoming = <UpcomingSession>[];
        final completed = <UpcomingSession>[];

        for (var session in allSessions) {
          if (session.dateTime.isAfter(now)) {
            upcoming.add(session);
          } else {
            completed.add(session);
          }
        }

        // Sort: Upcoming (nearest first)
        upcoming.sort((a, b) => a.dateTime.compareTo(b.dateTime));

        // Sort: Completed (most recent first)
        completed.sort((a, b) => b.dateTime.compareTo(a.dateTime));

        // Update observables
        upcomingSessions.assignAll(upcoming);
        completedSessions.assignAll(completed);

        debugPrint(
          '✅ Parsed ${upcoming.length} upcoming and ${completed.length} completed sessions.',
        );
      }
    } catch (e) {
      debugPrint('❌ Error fetching sessions: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Color _getColorForType(String type) {
    switch (type.toLowerCase()) {
      case 'match':
        return Colors.red;
      case 'training':
        return Colors.orange;
      case 'gym':
        return Colors.blue;
      case 'recovery':
        return Colors.green;
      default:
        return Colors.blueGrey;
    }
  }

  Future<void> fetchAttendanceData() async {
    try {
      isAttendanceLoading.value = true;

      // Get teamId: check direct 'teamId' key first, fallback to 'myCreatedTeams'
      String? teamId = await storage.read(key: "teamId");

      if (teamId == null || teamId.isEmpty) {
        String? myCreatedTeamsString = await storage.read(
          key: "myCreatedTeams",
        );
        if (myCreatedTeamsString != null && myCreatedTeamsString.isNotEmpty) {
          try {
            List<dynamic> teamIds = jsonDecode(myCreatedTeamsString);
            if (teamIds.isNotEmpty) {
              teamId = teamIds[0];
            }
          } catch (e) {
            debugPrint('❌ Error parsing teamIds: $e');
          }
        }
      }

      if (teamId == null || teamId.isEmpty) {
        debugPrint('❌ Team ID not found in storage');
        isAttendanceLoading.value = false;
        return;
      }

      final response = await _api.get<Map<String, dynamic>>(
        path: "/analytics/team/$teamId/attendance",
      );

      debugPrint('📊 Raw attendance response: $response');

      if (response != null) {
        if (response.containsKey('data') && response['data'] is List) {
          // New Structure: data is a list
          final List<dynamic> listData = response['data'];
          final attendanceData_ = AttendanceData.fromList(listData);
          attendanceData.value = attendanceData_;

          debugPrint(
            '✅ Loaded attendance data for team: $teamId using fromList',
          );
          debugPrint('📊 Match avg: ${attendanceData_.matchAverage}');
        } else {
          // Fallback or Old Structure
          Map<String, dynamic> dataToProcess;
          if (response.containsKey('data') && response['data'] is Map) {
            dataToProcess = response['data'];
          } else {
            dataToProcess = response;
          }

          final attendanceData_ = AttendanceData.fromJson(dataToProcess);
          attendanceData.value = attendanceData_;
          debugPrint(
            '✅ Loaded attendance data for team: $teamId using fromJson',
          );
        }

        if (attendanceData.value != null) {
          debugPrint(
            '📊 Final Match avg: ${attendanceData.value!.matchAverage}',
          );
          debugPrint(
            '📊 Final Training avg: ${attendanceData.value!.trainingAverage}',
          );
          debugPrint(
            '📊 Final Overall avg: ${attendanceData.value!.overallAverage}',
          );
        }
      }
    } catch (e) {
      debugPrint('❌ Error fetching attendance data: $e');
    } finally {
      isAttendanceLoading.value = false;
    }
  }
}
