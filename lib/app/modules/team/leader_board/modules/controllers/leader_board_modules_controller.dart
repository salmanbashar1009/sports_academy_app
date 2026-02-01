import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import '../../../../../core/services/api_services/api_service.dart';
import '../data/models/attendance_model.dart';

class LeaderBoardModulesController extends GetxController {
  final ApiService _api = ApiService();
  final storage = const FlutterSecureStorage();

  var isLoading = false.obs;
  var attendanceData = <AttendanceRecord>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchAttendanceData();
  }

  Future<void> fetchAttendanceData() async {
    try {
      isLoading.value = true;
      final teamId = await storage.read(key: 'teamId');

      if (teamId == null || teamId.isEmpty) {
        debugPrint('❌ Team ID not found');
        return;
      }

      debugPrint('📤 Fetching attendance data for team: $teamId');

      final response = await _api.get<Map<String, dynamic>>(
        path: '/analytics/team/$teamId/attendance',
      );

      if (response != null) {
        debugPrint('📥 Attendance response: $response');

        // Handle response wrapper
        List<dynamic> dataList = [];
        if (response.containsKey('data')) {
          dataList = response['data'] as List<dynamic>? ?? [];
        } else {
          dataList = response.values.first as List<dynamic>? ?? [];
        }

        final records = dataList
            .map(
              (item) => AttendanceRecord.fromJson(item as Map<String, dynamic>),
            )
            .toList();

        attendanceData.assignAll(records);

        // Sort by attendance rate (descending)
        attendanceData.sort(
          (a, b) => (b.overall.attendanceRate ?? 0).compareTo(
            a.overall.attendanceRate ?? 0,
          ),
        );

        debugPrint('✅ Loaded ${attendanceData.length} attendance records');
      } else {
        debugPrint('❌ Attendance response is null');
      }
    } catch (e, stack) {
      debugPrint('❌ Error fetching attendance: $e\n$stack');
    } finally {
      isLoading.value = false;
    }
  }
}
