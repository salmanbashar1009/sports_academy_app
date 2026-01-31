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
      final teamId = await storage.read(key: 'teamId');

      if (teamId == null) {
        debugPrint('❌ Team ID not found');
        return;
      }

      debugPrint('📅 Fetching upcoming matches for team: $teamId');

      final response = await _api.get<Map<String, dynamic>>(
        path: '/matchSession?teamId=$teamId',
      );

      debugPrint('📊 Raw response type: ${response.runtimeType}');
      debugPrint('📊 Raw response: $response');

      if (response != null) {
        debugPrint('Response keys: ${response.keys.toList()}');

        List<dynamic>? matchesData;

        // The API returns { success, message, data: [...] }
        if (response['data'] != null) {
          final rawData = response['data'];
          debugPrint('📊 response[data] type: ${rawData.runtimeType}');
          debugPrint('📊 response[data]: $rawData');

          matchesData = rawData is List ? rawData : [rawData];
          debugPrint('✅ Extracted ${matchesData.length} total matches');
        } else {
          debugPrint('❌ No data field in response');
        }

        if (matchesData != null && matchesData.isNotEmpty) {
          debugPrint('🔍 Processing ${matchesData.length} matches...');

          final filtered = <dynamic>[];
          for (final match in matchesData) {
            final matchMap = match as Map<String, dynamic>;
            final status =
                matchMap['status']?.toString().toLowerCase() ?? 'unknown';
            debugPrint(
              '   Match: ${matchMap['opponentTeamName'] ?? 'Unknown'}, Status: $status',
            );

            if (status == 'upcoming') {
              filtered.add(match);
            }
          }

          debugPrint('✅ Filtered ${filtered.length} upcoming matches');

          final matches = filtered.map((matchData) {
            return Match(
              id: matchData['_id'] ?? matchData['id'] ?? '',
              teamA: 'Your Team',
              teamB: matchData['opponentTeamName'] ?? 'Opponent',
              result: matchData['note'] ?? '',
              date: matchData['dateTime'] != null
                  ? DateTime.parse(matchData['dateTime'])
                  : DateTime.now(),
              locationName: matchData['locationName'] ?? 'TBD',
            );
          }).toList();

          upcomingMatches.assignAll(matches);
          debugPrint(
            '✅ Assigned ${matches.length} matches to upcomingMatches observable',
          );
          debugPrint('✅ Observable now has ${upcomingMatches.length} items');
        } else {
          debugPrint('❌ No match data found');
          upcomingMatches.clear();
        }
      } else {
        debugPrint('❌ Response is null');
        upcomingMatches.clear();
      }
    } catch (e, stackTrace) {
      debugPrint('❌ Error fetching upcoming matches: $e');
      debugPrint('Stack trace: $stackTrace');
    }
  }

  Future<void> fetchCompletedMatches() async {
    try {
      final teamId = await storage.read(key: 'teamId');

      if (teamId == null) {
        debugPrint('❌ Team ID not found');
        return;
      }

      debugPrint('📅 Fetching completed matches for team: $teamId');

      final response = await _api.get<Map<String, dynamic>>(
        path: '/matchSession?teamId=$teamId',
      );

      debugPrint('📊 Raw response type: ${response.runtimeType}');
      debugPrint('📊 Raw response: $response');

      if (response != null) {
        debugPrint('Response keys: ${response.keys.toList()}');

        List<dynamic>? matchesData;

        // The API returns { success, message, data: [...] }
        if (response['data'] != null) {
          final rawData = response['data'];
          debugPrint('📊 response[data] type: ${rawData.runtimeType}');
          debugPrint('📊 response[data]: $rawData');

          matchesData = rawData is List ? rawData : [rawData];
          debugPrint('✅ Extracted ${matchesData.length} total matches');
        } else {
          debugPrint('❌ No data field in response');
        }

        if (matchesData != null && matchesData.isNotEmpty) {
          debugPrint('🔍 Processing ${matchesData.length} matches...');

          final filtered = <dynamic>[];
          for (final match in matchesData) {
            final matchMap = match as Map<String, dynamic>;
            final status =
                matchMap['status']?.toString().toLowerCase() ?? 'unknown';
            debugPrint(
              '   Match: ${matchMap['opponentTeamName'] ?? 'Unknown'}, Status: $status',
            );

            if (status == 'completed') {
              filtered.add(match);
            }
          }

          debugPrint('✅ Filtered ${filtered.length} completed matches');

          final matches = filtered.map((matchData) {
            return Match(
              id: matchData['_id'] ?? matchData['id'] ?? '',
              teamA: 'Your Team',
              teamB: matchData['opponentTeamName'] ?? 'Opponent',
              result: matchData['matchResult'] ?? '',
              date: matchData['dateTime'] != null
                  ? DateTime.parse(matchData['dateTime'])
                  : DateTime.now(),
              locationName: matchData['locationName'] ?? 'TBD',
            );
          }).toList();

          completedMatches.assignAll(matches);
          debugPrint(
            '✅ Assigned ${matches.length} matches to completedMatches observable',
          );
          debugPrint('✅ Observable now has ${completedMatches.length} items');
        } else {
          debugPrint('❌ No match data found');
          completedMatches.clear();
        }
      } else {
        debugPrint('❌ Response is null');
        completedMatches.clear();
      }
      isLoading.value = false;
    } catch (e, stackTrace) {
      debugPrint('❌ Error fetching completed matches: $e');
      debugPrint('Stack trace: $stackTrace');
      isLoading.value = false;
    }
  }
}
