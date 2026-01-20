import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:bikelog_strive_app/app/core/services/api_services/api_service.dart';

class UpcomingMatchViewController extends GetxController {
  final selectedTabIndex = 0.obs;

  // Match details
  final matchId = ''.obs;
  final opponentTeamName = ''.obs;
  final dateTime = Rx<DateTime?>(null);
  final locationName = ''.obs;
  final sport = ''.obs;
  final competition = ''.obs;
  final note = ''.obs;
  final matchResult = Rx<String?>(null);

  // Attendance details
  final attendanceDetails = <Map<String, dynamic>>[].obs;

  final isLoading = false.obs;

  final storage = const FlutterSecureStorage();
  final _api = ApiService();

  @override
  void onInit() {
    super.onInit();
    // Get matchId from navigation arguments
    final arguments = Get.arguments;
    if (arguments != null && arguments['matchId'] != null) {
      matchId.value = arguments['matchId'];
      fetchMatchDetails();
    }
  }

  Future<void> fetchMatchDetails() async {
    try {
      isLoading.value = true;
      debugPrint('📅 Fetching match details for ID: ${matchId.value}');

      final token = await storage.read(key: 'accessToken');

      final response = await _api.get<Map<String, dynamic>>(
        path: '/matchSession/${matchId.value}',
        token: token,
      );

      if (response != null) {
        final data = response['data'] ?? response;

        debugPrint('✅ Match details received: ${data['opponentTeamName']}');

        opponentTeamName.value = data['opponentTeamName'] ?? '';
        dateTime.value = data['dateTime'] != null
            ? DateTime.parse(data['dateTime'])
            : null;
        locationName.value = data['locationName'] ?? '';
        sport.value = data['sport'] ?? 'soccer';

        // --- ADD THIS LINE ---
        competition.value = data['competition'] ?? 'Match'; // Populates the competition
        // --- END ADDITION ---

        if (data['attendanceDetails'] != null) {
          final attendanceList = List<Map<String, dynamic>>.from(
            data['attendanceDetails'].map(
                  (item) => {
                'playerId': item['playerId']['_id'],
                'firstName': item['playerId']['firstName'] ?? '',
                'lastName': item['playerId']['lastName'] ?? '',
                'isAttending': item['isAttending'],
                'absenceReason': item['absenceReason'],
              },
            ),
          );
          attendanceDetails.assignAll(attendanceList);
          debugPrint('✅ Loaded ${attendanceList.length} players');
        }
      } else {
        debugPrint('❌ No match data found');
      }
    } catch (e) {
      debugPrint('❌ Error fetching match details: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
