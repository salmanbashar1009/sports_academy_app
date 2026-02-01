import 'package:flutter/material.dart';
import 'package:get/get.dart' hide FormData, MultipartFile;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';
import 'dart:convert';
import '../../../../data/models/match_model/match_model.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/api_services/api_service.dart';

enum MatchTab { upcoming, completed }

class MatchController extends GetxController {
  final Rx<MatchTab> selectedTab = MatchTab.upcoming.obs;

  final RxList<Match> upcomingMatches = <Match>[].obs;
  final RxList<Match> completedMatches = <Match>[].obs;
  final RxBool isLoading = true.obs;

  // Match statistics
  final RxList<Map<String, dynamic>> matchStats = <Map<String, dynamic>>[].obs;

  // API stats data
  final RxInt upcomingMatchesCount = 0.obs;
  final RxInt winMatches = 0.obs;
  final RxInt drawMatches = 0.obs;
  final RxInt lossMatches = 0.obs;
  final RxInt winRate = 0.obs;

  final storage = const FlutterSecureStorage();
  final ApiService _api = ApiService();

  @override
  void onInit() {
    super.onInit();
    fetchMatchAnalytics();
    fetchUpcomingMatches();
    // fetchCompletedMatches(); // Now handled by fetchUpcomingMatches
  }

  /// =====================
  /// FETCH MATCH ANALYTICS
  /// =====================
  Future<void> fetchMatchAnalytics() async {
    try {
      final teamId = await storage.read(key: 'teamId');

      if (teamId == null) {
        debugPrint('❌ Team ID not found');
        return;
      }

      debugPrint('📊 Fetching match analytics for team: $teamId');

      // Attempting query parameter format as well if path format fails
      final response = await _api.get<Map<String, dynamic>>(
        path: '/matchSession/teamMatchAnalysis?teamId=$teamId',
      );

      if (response != null && response['data'] != null) {
        final data = response['data'] as Map<String, dynamic>;

        upcomingMatchesCount.value = data['upcomingMatches'] as int? ?? 0;
        winMatches.value = data['winMatches'] as int? ?? 0;
        drawMatches.value = data['drawMatches'] as int? ?? 0;
        lossMatches.value = data['lossMatches'] as int? ?? 0;
        winRate.value = data['winRate'] as int? ?? 0;

        debugPrint('✅ Match analytics loaded successfully');
        _initializeMatchStats();
        update();
      }
    } catch (e) {
      debugPrint('❌ Error fetching match analytics: $e');
      // Fallback to previous endpoint if the new one fails, or just keep it as is if it was working
      // Based on logs, it was /matchSession/team/$teamId/teamMatchAnalysis that was likely failing
    }
  }

  void _initializeMatchStats() {
    matchStats.assignAll([
      {
        'title': 'Upcoming',
        'value': '${upcomingMatchesCount.value}',
        'icon': Icons.calendar_today_outlined,
        'gradient': LinearGradient(
          colors: [
            AppColors.statUpcomingBg,
            AppColors.statUpcomingBg.withOpacity(0.5),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        'iconColor': AppColors.statUpcomingIcon,
        'textColor': AppColors.statUpcomingText,
      },
      {
        'title': 'Wins',
        'value': '${winMatches.value}',
        'icon': Icons.emoji_events_outlined,
        'gradient': LinearGradient(
          colors: [AppColors.statWinsBg, AppColors.statWinsBg.withOpacity(0.5)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        'iconColor': AppColors.statWinsIcon,
        'textColor': AppColors.statWinsText,
      },
      {
        'title': 'Draws',
        'value': '${drawMatches.value}',
        'icon': Icons.show_chart_outlined,
        'gradient': LinearGradient(
          colors: [
            AppColors.statDrawsBg,
            AppColors.statDrawsBg.withOpacity(0.5),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        'iconColor': AppColors.statDrawsIcon,
        'textColor': AppColors.statDrawsText,
      },
      {
        'title': 'Win Rate',
        'value': '${winRate.value}%',
        'icon': Icons.bar_chart_rounded,
        'gradient': LinearGradient(
          colors: [
            AppColors.statWinRateBg,
            AppColors.statWinRateBg.withOpacity(0.5),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        'iconColor': AppColors.statWinRateIcon,
        'textColor': AppColors.statWinRateText,
      },
    ]);
  }

  void setSelectedTab(MatchTab tab) {
    selectedTab.value = tab;
  }

  Future<void> createMatch({
    required String opponentTeamName,
    required String competition,
    required String locationName,
    required String note,
    required DateTime dateTime,
  }) async {
    try {
      final storage = const FlutterSecureStorage();
      final token = await storage.read(key: 'accessToken');
      final teamId = await storage.read(key: 'teamId');

      if (teamId == null) {
        debugPrint('❌ Team ID not found');
        Get.snackbar('Error', 'Team ID not found');
        return;
      }

      if (token == null) {
        debugPrint('❌ Token not found');
        Get.snackbar('Error', 'Authorization token not found');
        return;
      }

      debugPrint('📝 Creating match with opponent: $opponentTeamName');

      // Map display competition values to API values
      final competitionValue = _mapCompetitionValue(competition);
      debugPrint('🏆 Competition mapped: $competition → $competitionValue');

      // Prepare FormData (same as working session creation code)
      final formData = FormData();
      formData.fields.add(MapEntry('teamId', teamId));
      formData.fields.add(
        MapEntry('dateTime', dateTime.toUtc().toIso8601String()),
      );
      formData.fields.add(
        MapEntry('location', jsonEncode({'lat': 0, 'lng': 0})),
      );
      formData.fields.add(MapEntry('locationName', locationName.trim()));
      formData.fields.add(
        MapEntry('opponentTeamName', opponentTeamName.trim()),
      );
      formData.fields.add(MapEntry('competition', competitionValue));
      formData.fields.add(MapEntry('note', note.trim()));
      formData.fields.add(MapEntry('sport', 'soccer'));

      debugPrint('📦 FormData prepared with all fields');

      final response = await _api.post<Map<String, dynamic>>(
        path: '/matchSession',
        data: formData,
        token: token,
        rawToken: true,
      );

      if (response != null && response['success'] == true) {
        debugPrint('✅ Match created successfully');
        Get.snackbar(
          'Success',
          'Match created successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );

        // Refresh the match lists
        await Future.delayed(const Duration(seconds: 1));
        await fetchMatchAnalytics();
        await fetchUpcomingMatches();
        await fetchCompletedMatches();
      } else {
        debugPrint('❌ Failed to create match: ${response?['message']}');
        Get.snackbar(
          'Error',
          response?['message'] ?? 'Failed to create match',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      debugPrint('❌ Error creating match: $e');
      Get.snackbar(
        'Error',
        'Error creating match: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  /// Map display competition values to API values
  String _mapCompetitionValue(String competition) {
    final map = {
      'league': 'league',
      'challengeGame': 'challengeGame',
      'championship': 'championship',
      'cup': 'cup',
      'friendly': 'friendly',
    };
    return map[competition] ?? competition.toLowerCase();
  }

  Future<void> fetchUpcomingMatches() async {
    try {
      isLoading.value = true;
      final teamId = await storage.read(key: 'teamId');

      if (teamId == null) {
        debugPrint('❌ Team ID not found');
        isLoading.value = false;
        return;
      }

      debugPrint('📅 Fetching ALL matches for team: $teamId');

      final response = await _api.get<Map<String, dynamic>>(
        path: '/matchSession/team/$teamId',
      );

      if (response != null && response['data'] != null) {
        final rawData = response['data'];
        final List<dynamic> matchesData = rawData is List ? rawData : [rawData];
        
        debugPrint('✅ Extracted ${matchesData.length} total matches from API');

        final upcoming = <Match>[];
        final completed = <Match>[];
        final now = DateTime.now();

        for (var data in matchesData) {
           final matchMap = data as Map<String, dynamic>;
           // Parse Date
           String? dateStr = matchMap['date'] ?? matchMap['datetime'];
           DateTime? matchDate;
           if (dateStr != null) {
             matchDate = DateTime.tryParse(dateStr);
           }
           matchDate ??= DateTime.now();

           final match = Match(
              id: matchMap['_id'] ?? matchMap['id'] ?? '',
              teamA: 'Your Team', // Static as it's 'result' logic usually implies perspective
              teamB: matchMap['opponentTeamName'] ?? 'Opponent',
              result: matchMap['matchResult'] ?? '-', 
              date: matchDate,
              locationName: matchMap['locationName'] ?? 'TBD',
           );

           if (matchDate.isAfter(now)) {
             upcoming.add(match);
           } else {
             completed.add(match);
           }
        }

        // Sort lists
        upcoming.sort((a, b) => a.date.compareTo(b.date)); // Nearest first
        completed.sort((a, b) => b.date.compareTo(a.date)); // Recent first

        upcomingMatches.assignAll(upcoming);
        completedMatches.assignAll(completed);

        debugPrint('✅ Partitioned: ${upcoming.length} Upcoming, ${completed.length} Completed');
      } else {
        debugPrint('❌ No data found or response null');
        upcomingMatches.clear();
        completedMatches.clear();
      }
    } catch (e) {
      debugPrint('❌ Error fetching matches: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Deprecated/Redundant - data loaded in fetchUpcomingMatches
  Future<void> fetchCompletedMatches() async {
     // No-op or reload all if strictly needed, but avoid double fetch
  }
}
