// ignore_for_file: unused_import

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/api_services/api_service.dart';
import '../../../data/models/analytics/player_analytics_model.dart';
import '../../../data/models/analytics/player_match_stats_model.dart';
import './analytics_controller.dart';

class IndividualAnalysisController extends GetxController {
  final isLoading = true.obs;
  final isLoadingMatchStats = false.obs;
  final ApiService _api = ApiService();

  // Player analytics data
  final Rx<PlayerAnalyticsData?> playerAnalytics = Rx<PlayerAnalyticsData?>(
    null,
  );

  // Player info passed from previous screen
  String playerId = '';
  String playerName = '';
  String? playerImageUrl;

  @override
  void onInit() {
    super.onInit();

    // Reset state for new player
    isLoading.value = true;
    playerAnalytics.value = null;

    // Get arguments from previous screen
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null) {
      playerId = args['playerId'] ?? '';
      playerName = args['playerName'] ?? '';
      playerImageUrl = args['playerImageUrl'];

      if (playerId.isNotEmpty) {
        fetchPlayerAnalytics();
      } else {
        isLoading.value = false;
        debugPrint('⚠️ Player ID is empty in arguments');
      }
    } else {
      isLoading.value = false;
      debugPrint('⚠️ No arguments found for IndividualAnalysisController');
    }
  }

  /// Fetch player analytics from API - now gets all data including lastActive and matches
  Future<void> fetchPlayerAnalytics() async {
    try {
      isLoading.value = true;

      debugPrint('📊 Fetching analytics for player: $playerId');

      // Always fetch from API to get complete data including lastActive and matches
      await _fetchFromAPI();
    } catch (e) {
      debugPrint('❌ Error fetching player analytics: $e');
      playerAnalytics.value = null;
    } finally {
      isLoading.value = false;
    }
  }

  /// Fetch player analytics from API - gets all data including lastActive and matches
  Future<void> _fetchFromAPI() async {
    try {
      debugPrint('📊 Fetching player analytics from API for player: $playerId');

      final response = await _api
          .get<Map<String, dynamic>>(
            path: '/analytics/player/$playerId/player-analytics',
          )
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () =>
                throw Exception('API request timed out after 15 seconds'),
          );

      debugPrint('📥 Player Analytics Response: $response');

      if (response != null) {
        // Parse response - includes lastActive, matches, and attendance data
        final analyticsModel = PlayerAnalyticsModel.fromJson(response);
        playerAnalytics.value = analyticsModel.data;

        debugPrint('✅ Player analytics loaded successfully from API');
        debugPrint('📊 Matches: ${analyticsModel.data.playerMatches.length}');
        debugPrint('📅 Last Active: ${analyticsModel.data.lastActive}');
        debugPrint(
          '📊 Average Attendance: ${analyticsModel.data.attendanceSummary.overallPercentage}%',
        );
      } else {
        throw Exception('API returned null response');
      }
    } catch (e) {
      debugPrint('❌ Error fetching player analytics from API: $e');
      playerAnalytics.value = null;
      Get.snackbar(
        'Error',
        'Failed to load player analytics: ${e.toString()}',
        backgroundColor: Colors.red.shade100,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
      );
    }
  }

  /// Fetch match stats for a specific match
  Future<PlayerMatchStatsModel?> fetchMatchStats(String matchId) async {
    try {
      isLoadingMatchStats.value = true;

      debugPrint(
        '📊 Fetching match stats for player: $playerId, match: $matchId',
      );

      final response = await _api.get<Map<String, dynamic>>(
        path: '/analytics/player/$playerId/match/$matchId/stats',
      );

      debugPrint('📥 Match Stats Response: $response');

      if (response != null && response['success'] == true) {
        final statsModel = PlayerMatchStatsModel.fromJson(response);
        debugPrint('✅ Match stats loaded: ${statsModel.data.length} stats');
        return statsModel;
      }
      return null;
    } catch (e) {
      debugPrint('❌ Error fetching match stats: $e');
      Get.snackbar(
        'Error',
        'Failed to load match statistics',
        backgroundColor: Colors.red.shade100,
        snackPosition: SnackPosition.BOTTOM,
      );
      return null;
    } finally {
      isLoadingMatchStats.value = false;
    }
  }

  /// Refresh player analytics
  Future<void> refreshAnalytics() async {
    await fetchPlayerAnalytics();
  }
}
