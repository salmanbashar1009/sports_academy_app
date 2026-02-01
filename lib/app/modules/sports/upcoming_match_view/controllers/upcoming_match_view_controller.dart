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
  
  // Lineup details
  final playerMatchup = <Map<String, dynamic>>[].obs;
  final reservePlayers = <dynamic>[].obs;
  final savedFormation = ''.obs;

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

      if (response != null && response['success'] == true) {
        final data = response['data'] ?? response;

        debugPrint('✅ Match details received: ${data['opponentTeamName']}');

        opponentTeamName.value = data['opponentTeamName'] ?? '';
        
        dateTime.value = data['datetime'] != null
            ? DateTime.parse(data['datetime'])
            : (data['dateTime'] != null ? DateTime.parse(data['dateTime']) : null);
            
        locationName.value = data['locationName'] ?? '';
        sport.value = data['sport'] ?? 'soccer';
        competition.value = data['competition'] ?? 'Match';
        note.value = data['note'] ?? '';

        // Handle 'players' instead of 'attendanceDetails'
        final playersData = data['players'] ?? data['attendanceDetails'];

        if (playersData != null) {
          final attendanceList = List<Map<String, dynamic>>.from(
            playersData.map(
              (item) {
                final playerId = item['playerId'] ?? {};
                return {
                  'playerId': playerId['_id'] ?? '',
                  'firstName': playerId['firstName'] ?? '',
                  'lastName': playerId['lastName'] ?? '',
                  'isAttending': item['isAttending'] ?? false,
                  'absenceReason': item['absenceReason'],
                };
              },
            ),
          );
          attendanceDetails.assignAll(attendanceList);
        }

        // Store Lineup data
        final matchup = data['playerMatchup'] ?? data['lineUp'] ?? [];
        playerMatchup.assignAll(List<Map<String, dynamic>>.from(matchup));
        
        final reserves = data['reservePlayers'] ?? [];
        reservePlayers.assignAll(List<dynamic>.from(reserves));
        
        savedFormation.value = data['formation'] ?? '';
        
        debugPrint('✅ Loaded Lineup: ${playerMatchup.length} players, ${reservePlayers.length} reserves');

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
