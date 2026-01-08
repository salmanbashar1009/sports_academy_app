import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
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
    fetchCompletedMatches();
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

      final response = await _api.get<Map<String, dynamic>>(
        path: '/matchSession/team/$teamId/teamMatchAnalysis',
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

  void fetchUpcomingMatches() async {
    // Simulate fetching
    await Future.delayed(const Duration(seconds: 1));
    upcomingMatches.assignAll([]);
    update();
  }

  void fetchCompletedMatches() async {
    await Future.delayed(const Duration(seconds: 1));
    completedMatches.assignAll([]);
    isLoading.value = false;
    update();
  }
}
