import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import '../../../../../core/services/api_services/api_service.dart';
import '../data/models/attendance_model.dart';
import '../../../team_player_&_profile/modules/data/models/team_response_model.dart';

class LeaderBoardModulesController extends GetxController {
  final ApiService _api = ApiService();
  final storage = const FlutterSecureStorage();

  var isLoading = false.obs;
  var attendanceData = <AttendanceRecord>[].obs;
  var teamMembers = <TeamMember>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchData();
  }

  Future<void> fetchData() async {
    try {
      isLoading.value = true;
      final teamId = await storage.read(key: 'teamId');

      if (teamId == null || teamId.isEmpty) {
        debugPrint('❌ Team ID not found');
        return;
      }

      // Fetch both team members and attendance data
      await Future.wait([
        _fetchTeamMembers(teamId),
        _fetchAttendanceData(teamId),
      ]);

      // Map emails from team members to attendance records
      _mapEmailsToAttendance();
    } catch (e, stack) {
      debugPrint('❌ Error fetching data: $e\n$stack');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _fetchTeamMembers(String teamId) async {
    try {
      debugPrint('📤 Fetching team members for: $teamId');

      final response = await _api.get<Map<String, dynamic>>(
        path: '/team/$teamId',
      );

      if (response != null) {
        Map<String, dynamic> responseData = response;
        if (response.containsKey('data') &&
            response['data'] is Map<String, dynamic>) {
          responseData = response['data'];
        }

        final team = TeamResponse.fromJson(responseData);
        teamMembers.assignAll(team.members);
        debugPrint('✅ Loaded ${teamMembers.length} team members');
      }
    } catch (e) {
      debugPrint('❌ Error fetching team members: $e');
    }
  }

  Future<void> _fetchAttendanceData(String teamId) async {
    try {
      debugPrint('📤 Fetching attendance data for team: $teamId');

      dynamic response;
      try {
        // Use dynamic without type parameter to avoid Dio casting issues
        final result = await _api.get(
          path: '/analytics/team/$teamId/attendance',
        );
        response = result;
      } catch (e) {
        debugPrint('❌ Error in API call: $e');
        return;
      }

      if (response == null) {
        debugPrint('❌ Attendance response is null');
        return;
      }

      debugPrint('📥 Analytics Response Type: ${response.runtimeType}');
      debugPrint('📥 Analytics Response: $response');

      List<dynamic> dataList = [];

      // Handle different response structures - be very defensive
      if (response is Map && response.containsKey('data')) {
        final data = response['data'];
        if (data is List) {
          dataList = data;
        } else if (data is Map) {
          dataList = [data];
        }
      } else if (response is List) {
        dataList = response;
      } else {
        debugPrint('⚠️ Unexpected response structure: $response');
        return;
      }

      if (dataList.isEmpty) {
        debugPrint('⚠️ No attendance data found in response');
        return;
      }

      debugPrint('📊 Processing ${dataList.length} attendance records');

      // Convert to AttendanceRecord objects
      final records = <AttendanceRecord>[];
      for (var item in dataList) {
        try {
          if (item is Map<String, dynamic>) {
            records.add(AttendanceRecord.fromJson(item));
          }
        } catch (e) {
          debugPrint('⚠️ Error parsing attendance record: $e');
        }
      }

      attendanceData.assignAll(records);

      // Sort by attendance rate (descending)
      attendanceData.sort(
        (a, b) => (b.overall.attendanceRate ?? 0).compareTo(
          a.overall.attendanceRate ?? 0,
        ),
      );

      debugPrint('✅ Loaded ${attendanceData.length} attendance records');
    } catch (e, stack) {
      debugPrint('❌ Error fetching attendance analytics: $e');
      debugPrint('Stack trace: $stack');
    }
  }

  void _mapEmailsToAttendance() {
    for (var i = 0; i < attendanceData.length; i++) {
      final record = attendanceData[i];

      // Try to find matching team member by userId (playerId) or name
      final matchingMember = teamMembers.firstWhereOrNull(
        (member) =>
            member.userId == record.playerId ||
            member.fullName.toLowerCase() == record.fullName.toLowerCase(),
      );

      // Update the record with email if found
      if (matchingMember != null && matchingMember.email.isNotEmpty) {
        attendanceData[i] = AttendanceRecord(
          id: record.id,
          playerId: record.playerId,
          firstName: record.firstName,
          lastName: record.lastName,
          position: record.position,
          email: matchingMember.email,
          sessionStats: record.sessionStats,
          matchStats: record.matchStats,
          overall: record.overall,
        );
        debugPrint(
          '✅ Mapped email for ${record.fullName}: ${matchingMember.email}',
        );
      } else {
        debugPrint('⚠️ No email found for ${record.fullName}');
      }
    }
  }
}
