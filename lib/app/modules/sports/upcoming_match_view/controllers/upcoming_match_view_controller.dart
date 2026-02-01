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

      // The URL is already built into the ApiService or using full path
      final response = await _api.get<Map<String, dynamic>>(
        path: '/matchSession/${matchId.value}',
        token: token,
      );

      if (response != null && response['success'] == true) {
        final data = response['data'];

        debugPrint('✅ Match details received: ${data['opponentTeamName']}');

        opponentTeamName.value = data['opponentTeamName'] ?? '';
        
        // Handle datetime (note lowercase 'datetime' in JSON)
        dateTime.value = data['datetime'] != null
            ? DateTime.parse(data['datetime'])
            : null;
            
        locationName.value = data['locationName'] ?? '';
        sport.value = data['sport'] ?? 'soccer';
        competition.value = data['competition'] ?? 'Match';
        note.value = data['note'] ?? '';

        // Based on new API response structure: "players" instead of "attendanceDetails"
        if (data['players'] != null) {
          final playersList = List<Map<String, dynamic>>.from(
            data['players'].map(
              (item) {
                final playerIdData = item['playerId'] ?? {};
                return {
                  'playerId': playerIdData['_id'] ?? '',
                  'firstName': playerIdData['firstName'] ?? '',
                  'lastName': playerIdData['lastName'] ?? '',
                  'isAttending': item['isAttending'] ?? false,
                  'absenceReason': item['absenceReason'],
                  'role': item['role'],
                };
              },
            ),
          );
          attendanceDetails.assignAll(playersList);
          debugPrint('✅ Loaded ${playersList.length} players into attendanceDetails');
        }
      } else {
        debugPrint('❌ No match data found or success is false');
      }
    } catch (e) {
      debugPrint('❌ Error fetching match details: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
