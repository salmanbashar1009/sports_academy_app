import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:bikelog_strive_app/app/core/services/api_services/api_service.dart';

class UpcomingMatchViewController extends GetxController {
  final selectedTabIndex = 0.obs;

  // Match details
  final matchId = ''.obs;
  final teamId = ''.obs;
  final teamName = ''.obs;
  final opponentTeamName = ''.obs;
  final dateTime = Rx<DateTime?>(null);
  final meetAt = Rx<DateTime?>(null);
  final locationName = ''.obs;
  final sport = ''.obs;
  final competition = ''.obs;
  final note = ''.obs;
  final matchResult = Rx<String?>(null);
  final isReminder = false.obs;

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

        // Team Info
        if (data['teamId'] != null) {
          teamId.value = data['teamId']['_id'] ?? '';
          teamName.value = data['teamId']['teamName'] ?? '';
        }

        opponentTeamName.value = data['opponentTeamName'] ?? '';

        // Dates
        dateTime.value = data['datetime'] != null
            ? DateTime.parse(data['datetime'])
            : (data['dateTime'] != null
                ? DateTime.parse(data['dateTime'])
                : null);

        meetAt.value = data['meetAt'] != null
            ? DateTime.parse(data['meetAt'])
            : null;

        locationName.value = data['locationName'] ?? '';
        sport.value = data['sport'] ?? 'soccer';
        competition.value = data['competition'] ?? 'Match';
        note.value = data['note'] ?? '';
        isReminder.value = data['isReminder'] ?? false;
        matchResult.value = data['matchResult'];
        savedFormation.value = data['formation'] ?? '';

        // Attendance Mapping
        final playersData = data['players'] ?? data['attendanceDetails'];
        if (playersData != null) {
          final attendanceList = List<Map<String, dynamic>>.from(
            (playersData as List).map(
              (item) {
                final playerInfo = item['playerId'] ?? {};
                return {
                  'playerId': playerInfo['_id'] ?? '',
                  'firstName': playerInfo['firstName'] ?? '',
                  'lastName': playerInfo['lastName'] ?? '',
                  'isAttending': item['isAttending'], // keeps null, true, or false
                  'absenceReason': item['absenceReason'],
                  'role': item['role'],
                  'lineupPosition': item['lineupPosition'],
                };
              },
            ),
          );
          attendanceDetails.assignAll(attendanceList);
        }

        // Lineup Mapping
        // If playerMatchup is explicitly provided in the root, use it.
        // Otherwise, you might want to derive it from players with 'main' role.
        final matchup = data['playerMatchup'] ?? data['lineUp'] ?? [];
        playerMatchup.assignAll(List<Map<String, dynamic>>.from(matchup));

        // Reserve Players Mapping
        // If reservePlayers is explicitly provided in the root, use it.
        final reserves = data['reservePlayers'] ?? [];
        if (reserves.isNotEmpty) {
          reservePlayers.assignAll(List<dynamic>.from(reserves));
        } else if (playersData != null) {
          // Fallback: derive from players array if root reservePlayers is empty
          final derivedReserves = (playersData as List)
              .where((p) => p['role'] == 'reserve')
              .toList();
          reservePlayers.assignAll(derivedReserves);
        }

        debugPrint(
          '✅ Loaded Match: ${attendanceDetails.length} players. '
          'Lineup: ${playerMatchup.length}, Reserves: ${reservePlayers.length}',
        );
      } else {
        debugPrint('❌ No match data found or success is false');
      }
    } catch (e) {
      debugPrint('❌ Error fetching match details: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteSession() async {
    try {
      isLoading.value = true;
      
      if (matchId.value.isEmpty) {
        Get.snackbar(
          'Error',
          'Session ID not found',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      debugPrint('🗑️ Deleting session: ${matchId.value}');

      final response = await _api.delete<Map<String, dynamic>>(
        path: '/sessions/${matchId.value}',
      );

      if (response != null) {
        debugPrint('✅ Session deleted successfully');
        Get.snackbar(
          'Success',
          'Session deleted successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        
        // Go back after successful deletion
        await Future.delayed(const Duration(milliseconds: 500));
        Get.back(result: true);
      } else {
        Get.snackbar(
          'Error',
          'Failed to delete session',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      debugPrint('❌ Error deleting session: $e');
      Get.snackbar(
        'Error',
        'Failed to delete session: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
