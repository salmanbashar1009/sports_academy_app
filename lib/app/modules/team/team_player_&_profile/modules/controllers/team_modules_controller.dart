import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../../core/services/api_services/api_service.dart';
import '../data/models/team_response_model.dart';
import '../../../leader_board/modules/data/models/attendance_model.dart';

class TeamModulesController extends GetxController {
  final ApiService _api = ApiService();
  final storage = const FlutterSecureStorage();

  var isLoading = false.obs;
  var approvedMembers = <TeamMember>[].obs;
  var pendingMembers = <TeamMember>[].obs;
  var teamData = Rx<TeamResponse?>(null);

  // Attendance data for stats (Training, Matches, Gym)
  var attendanceData = <AttendanceRecord>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchTeamDetails();
    fetchAttendanceStats();
  }

  Future<void> fetchTeamDetails() async {
    try {
      isLoading.value = true;
      // Get the team ID stored during login
      String? teamIdString = await storage.read(key: 'teamId');

      debugPrint('📤 Fetching team details for ID: $teamIdString');

      if (teamIdString != null && teamIdString.isNotEmpty) {
        final response = await _api.get<Map<String, dynamic>>(
          path: '/team/$teamIdString',
        );

        if (response != null) {
          debugPrint('📥 Team response: $response');

          // Handle response wrapper (if data is inside 'data' field)
          Map<String, dynamic> responseData = response;
          if (response.containsKey('data') &&
              response['data'] is Map<String, dynamic>) {
            responseData = response['data'];
          }

          final team = TeamResponse.fromJson(responseData);
          teamData.value = team;

          // Separate members by status
          approvedMembers.clear();
          pendingMembers.clear();

          for (var member in team.members) {
            if (member.status == 'approved') {
              approvedMembers.add(member);
            } else if (member.status == 'pending') {
              pendingMembers.add(member);
            }
          }

          debugPrint('✅ Loaded ${approvedMembers.length} approved members');
          debugPrint('✅ Loaded ${pendingMembers.length} pending members');
        } else {
          debugPrint('❌ Team response is null');
        }
      } else {
        debugPrint('❌ No team ID found in storage');
      }
    } catch (e, stack) {
      debugPrint('❌ Error fetching team details: $e\n$stack');
    } finally {
      isLoading.value = false;
    }
  }

  /// Fetch attendance stats (Training, Matches, Gym) from API
  Future<void> fetchAttendanceStats() async {
    try {
      String? teamId = await storage.read(key: 'teamId');

      if (teamId == null) {
        debugPrint('❌ Team ID not found in storage');
        return;
      }

      debugPrint('📊 Fetching attendance stats for team: $teamId');

      final response = await _api.get<Map<String, dynamic>>(
        path: '/analytics/team/$teamId/attendance',
      );

      if (response != null) {
        debugPrint('📥 Attendance stats response: $response');

        List<AttendanceRecord> records = [];

        // Handle response wrapper (if data is inside 'data' field)
        final responseData = response['data'] ?? response;

        if (responseData is List) {
          records = List<AttendanceRecord>.from(
            responseData.map(
              (item) => AttendanceRecord.fromJson(item as Map<String, dynamic>),
            ),
          );
        } else if (responseData is Map<String, dynamic>) {
          if (responseData['records'] is List) {
            records = List<AttendanceRecord>.from(
              (responseData['records'] as List).map(
                (item) =>
                    AttendanceRecord.fromJson(item as Map<String, dynamic>),
              ),
            );
          }
        }

        attendanceData.value = records;
        debugPrint('✅ Loaded ${records.length} attendance records');
      } else {
        debugPrint('❌ Attendance stats response is null');
      }
    } catch (e, stack) {
      debugPrint('❌ Error fetching attendance stats: $e\n$stack');
    }
  }

  /// Get attendance record for a specific player
  AttendanceRecord? getAttendanceForPlayer(String playerId) {
    try {
      return attendanceData.firstWhere((record) => record.playerId == playerId);
    } catch (e) {
      return null;
    }
  }
}
