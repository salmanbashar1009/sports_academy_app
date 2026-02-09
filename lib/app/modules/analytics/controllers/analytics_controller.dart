import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

import '../../../core/services/api_services/api_service.dart';
import '../../../data/models/analytics/attendance_analytics_model.dart';
import '../../../data/models/analytics/top_contributors_model.dart';
import '../../../data/models/analytics/player_list_model.dart';
import '../../../data/models/analytics/fitness_analytics_model_v2.dart';
import '../../team/leader_board/modules/data/models/attendance_model.dart';

class AnalyticsController extends GetxController
    with GetSingleTickerProviderStateMixin {
  late TabController tabController;

  final isLoading = true.obs;
  final isLoadingPlayers = false.obs;
  final isLoadingFitness = false.obs;

  final count = 0.obs;

  // API Service
  final ApiService _api = ApiService();
  final storage = const FlutterSecureStorage();

  // Attendance data for different session types
  final matchAttendanceData = <PlayerAttendance>[].obs; // from matchStats
  final gymAttendanceData = <PlayerAttendance>[].obs; // from overall stats
  final recoveryAttendanceData =
      <PlayerAttendance>[].obs; // unused (future use)
  final trainingAttendanceData = <PlayerAttendance>[].obs; // from sessionStats
  final personalSessionsData = <String, int>{}.obs;

  // Player list for Individual tab
  final playerList = <PlayerInfo>[].obs;

  // Fitness analytics data
  final fitnessAnalytics = Rx<FitnessAnalyticsResponse?>(null);

  @override
  void onInit() {
    super.onInit();

    // Check if a specific tab was requested via arguments
    final selectedTab = Get.arguments?['selectedTab'] as int?;
    final initialIndex =
        (selectedTab != null && selectedTab >= 0 && selectedTab < 2)
        ? selectedTab
        : 0;

    tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: initialIndex,
    );

    fetchAttendanceAnalytics();

    // If starting on Fitness Analytics tab, fetch it immediately
    if (initialIndex == 1) {
      fetchFitnessAnalytics();
    }

    // Listen to tab changes
    tabController.addListener(() {
      if (tabController.index == 1) {
        // Fitness Analytics tab selected
        if (fitnessAnalytics.value == null) {
          fetchFitnessAnalytics();
        }
      }
    });
  }

  @override
  void onClose() {
    tabController.dispose();
    super.onClose();
  }

  void increment() => count.value++;

  /// Fetch attendance analytics from API
  Future<void> fetchAttendanceAnalytics() async {
    try {
      isLoading.value = true;

      // Get teamId from secure storage
      final teamId = await storage.read(key: 'teamId');

      if (teamId == null) {
        debugPrint('❌ Team ID not found in storage');
        isLoading.value = false;
        return;
      }

      debugPrint('📊 Fetching attendance analytics for team: $teamId');

      dynamic response;
      try {
        response = await _api.get(path: '/analytics/team/$teamId/attendance');
      } catch (e) {
        debugPrint('❌ Error in API call: $e');
        isLoading.value = false;
        return;
      }

      debugPrint('📥 Analytics Response: $response');

      if (response == null) {
        debugPrint('⚠️ Response is null');
        isLoading.value = false;
        return;
      }

      // Handle different response structures
      List<dynamic> dataList = [];

      if (response is Map && response.containsKey('data')) {
        final data = response['data'];
        if (data is List) {
          dataList = data;
        } else if (data is Map) {
          dataList = [data];
        }
      } else if (response is List) {
        dataList = response;
      }

      if (dataList.isEmpty) {
        debugPrint('⚠️ No attendance data found in response');
        isLoading.value = false;
        return;
      }

      // Parse all attendance records
      final attendanceRecords = <AttendanceRecord>[];
      for (var item in dataList) {
        try {
          if (item is Map<String, dynamic>) {
            attendanceRecords.add(AttendanceRecord.fromJson(item));
          }
        } catch (e) {
          debugPrint('⚠️ Error parsing attendance record: $e');
        }
      }

      if (attendanceRecords.isNotEmpty) {
        // Map sessionStats to trainingAttendanceData
        trainingAttendanceData.assignAll(
          attendanceRecords.map((record) {
            final attendanceRate = record.sessionStats.total > 0
                ? (record.sessionStats.attended / record.sessionStats.total) *
                      100
                : 0.0;
            return PlayerAttendance(
              player: Player(
                id: record.playerId,
                firstName: record.firstName,
                lastName: record.lastName,
              ),
              attendancePercentage: attendanceRate,
            );
          }).toList(),
        );

        // Map matchStats to matchAttendanceData
        matchAttendanceData.assignAll(
          attendanceRecords.map((record) {
            final attendanceRate = record.matchStats.total > 0
                ? (record.matchStats.attended / record.matchStats.total) * 100
                : 0.0;
            return PlayerAttendance(
              player: Player(
                id: record.playerId,
                firstName: record.firstName,
                lastName: record.lastName,
              ),
              attendancePercentage: attendanceRate,
            );
          }).toList(),
        );

        // Map overall stats to gymAttendanceData
        gymAttendanceData.assignAll(
          attendanceRecords.map((record) {
            return PlayerAttendance(
              player: Player(
                id: record.playerId,
                firstName: record.firstName,
                lastName: record.lastName,
              ),
              attendancePercentage: record.overall.attendanceRate ?? 0.0,
            );
          }).toList(),
        );

        debugPrint('✅ Analytics data loaded successfully');
        debugPrint('📊 Sessions: ${trainingAttendanceData.length} records');
        debugPrint('📊 Matches: ${matchAttendanceData.length} records');
        debugPrint('📊 Overall: ${gymAttendanceData.length} records');
      }
    } catch (e, stack) {
      debugPrint('❌ Error fetching attendance analytics: $e');
      debugPrint('Stack trace: $stack');
      Get.snackbar(
        'Error',
        'Failed to load analytics data',
        backgroundColor: Colors.red.shade100,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Calculate top contributors from existing attendance data
  /// Matches players by ID across all session types and calculates average attendance
  List<TopContributor> get topContributors {
    // Map to store player ID -> list of attendance percentages
    final Map<String, List<double>> playerAttendanceMap = {};
    final Map<String, PlayerAttendance> playerDataMap = {};

    // Collect attendance data from all session types
    final allAttendanceData = [
      ...matchAttendanceData,
      ...gymAttendanceData,
      ...recoveryAttendanceData,
      ...trainingAttendanceData,
    ];

    // Group by player ID
    for (var attendance in allAttendanceData) {
      final playerId = attendance.player.id;

      if (!playerAttendanceMap.containsKey(playerId)) {
        playerAttendanceMap[playerId] = [];
        playerDataMap[playerId] = attendance;
      }

      playerAttendanceMap[playerId]!.add(attendance.attendancePercentage);
    }

    // Calculate average attendance for each player
    final List<TopContributor> contributors = [];

    playerAttendanceMap.forEach((playerId, attendances) {
      final averageAttendance =
          attendances.reduce((a, b) => a + b) / attendances.length;
      final playerData = playerDataMap[playerId]!;

      contributors.add(
        TopContributor(
          player: playerData.player,
          overallAttendance: averageAttendance,
          rank: 0, // Will be set after sorting
        ),
      );
    });

    // Sort by overall attendance (descending) and assign ranks
    contributors.sort(
      (a, b) => b.overallAttendance.compareTo(a.overallAttendance),
    );

    // Assign ranks
    for (int i = 0; i < contributors.length; i++) {
      contributors[i] = TopContributor(
        player: contributors[i].player,
        overallAttendance: contributors[i].overallAttendance,
        rank: i + 1,
      );
    }

    // Return top 3
    return contributors.take(3).toList();
  }

  /// Fetch player list from API for Individual tab
  Future<void> fetchPlayerList() async {
    try {
      isLoadingPlayers.value = true;

      // Get teamId from secure storage
      final teamId = await storage.read(key: 'teamId');

      if (teamId == null) {
        debugPrint('❌ Team ID not found in storage');
        isLoadingPlayers.value = false;
        return;
      }

      debugPrint('👥 Fetching player list for team: $teamId');

      final response = await _api.get<Map<String, dynamic>>(
        path: '/analytics/team/$teamId/player-list',
      );

      debugPrint('📥 Player List Response: $response');

      if (response != null && response['success'] == true) {
        final playerListModel = PlayerListModel.fromJson(response);

        // Update player list
        playerList.assignAll(playerListModel.data);

        debugPrint('✅ Player list loaded: ${playerList.length} players');
      }
    } catch (e) {
      debugPrint('❌ Error fetching player list: $e');
      Get.snackbar(
        'Error',
        'Failed to load player list',
        backgroundColor: Colors.red.shade100,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoadingPlayers.value = false;
    }
  }

  /// Fetch fitness analytics from API
  Future<void> fetchFitnessAnalytics() async {
    try {
      isLoadingFitness.value = true;

      // Get teamId from secure storage
      final teamId = await storage.read(key: 'teamId');

      if (teamId == null) {
        debugPrint('❌ Team ID not found in storage');
        isLoadingFitness.value = false;
        return;
      }

      debugPrint('💪 Fetching fitness analytics for team: $teamId');

      dynamic response;
      try {
        response = await _api.get(
          path: '/analytics/team/$teamId/player-fitness-analytics',
        );
      } catch (e) {
        debugPrint('❌ Error in API call: $e');
        isLoadingFitness.value = false;
        return;
      }

      debugPrint('📥 Fitness Analytics Response: $response');

      if (response != null) {
        final fitnessModel = FitnessAnalyticsResponse.fromJson(response);
        fitnessAnalytics.value = fitnessModel;

        debugPrint(
          '✅ Fitness analytics loaded: ${fitnessModel.data.length} tests',
        );
        fitnessModel.data.forEach((testName, scores) {
          debugPrint('📊 $testName: ${scores.length} players');
        });
      }
    } catch (e, stack) {
      debugPrint('❌ Error fetching fitness analytics: $e');
      debugPrint('Stack trace: $stack');
      Get.snackbar(
        'Error',
        'Failed to load fitness analytics',
        backgroundColor: Colors.red.shade100,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoadingFitness.value = false;
    }
  }

  ///fitness
  final touchedIndex = Rx<int?>(null);

  final List<FlSpot> blueLineData = [
    const FlSpot(0, 100),
    const FlSpot(1, 160),
    const FlSpot(1.5, 140),
    const FlSpot(2, 200),
    const FlSpot(3, 310),
    const FlSpot(3.5, 280),
  ];

  final List<FlSpot> yellowLineData = [
    const FlSpot(0, 20),
    const FlSpot(1, 80),
    const FlSpot(1.5, 50),
    const FlSpot(2, 120),
    const FlSpot(3, 220),
    const FlSpot(3.5, 160),
  ];

  final Map<int, String> labels = {1: '5.23s', 2: '+2.3%', 3: '-1.4%'};

  final Map<int, String> testNames = {
    0: 'Test 1',
    1: 'Test 1',
    2: 'Test 2',
    3: 'Test 3',
  };

  /// Get attendance rankings from all attendance data
  /// Returns a list of players sorted by overall attendance percentage
  List<AttendanceRankingData> getAttendanceRankings() {
    // Map to store player ID -> attendance data for each type
    final Map<String, PlayerRankingData> playerRankingMap = {};

    // Helper function to add attendance data
    void addAttendanceData(
      List<PlayerAttendance> attendanceList,
      String sessionType,
    ) {
      for (var attendance in attendanceList) {
        final playerId = attendance.player.id;

        if (!playerRankingMap.containsKey(playerId)) {
          playerRankingMap[playerId] = PlayerRankingData(
            player: attendance.player,
            playerName: attendance.displayName,
          );
        }

        switch (sessionType) {
          case 'training':
            playerRankingMap[playerId]!.trainingAttendance =
                attendance.attendancePercentage;
            break;
          case 'match':
            playerRankingMap[playerId]!.matchAttendance =
                attendance.attendancePercentage;
            break;
          case 'gym':
            playerRankingMap[playerId]!.gymAttendance =
                attendance.attendancePercentage;
            break;
          case 'recovery':
            playerRankingMap[playerId]!.recoveryAttendance =
                attendance.attendancePercentage;
            break;
        }
      }
    }

    // Add all attendance data
    addAttendanceData(trainingAttendanceData, 'training'); // Sessions
    addAttendanceData(matchAttendanceData, 'match'); // Matches
    addAttendanceData(gymAttendanceData, 'gym'); // Overall/Combined
    addAttendanceData(recoveryAttendanceData, 'recovery'); // Unused

    // Convert to list and calculate overall attendance
    final rankings = playerRankingMap.values.map((data) {
      final attendances = <double>[];

      if (data.trainingAttendance != null) {
        attendances.add(data.trainingAttendance!);
      }
      if (data.matchAttendance != null) {
        attendances.add(data.matchAttendance!);
      }
      if (data.gymAttendance != null) {
        attendances.add(data.gymAttendance!);
      }
      if (data.recoveryAttendance != null) {
        attendances.add(data.recoveryAttendance!);
      }

      final overallAttendance = attendances.isNotEmpty
          ? attendances.reduce((a, b) => a + b) / attendances.length
          : 0.0;

      // Get personal sessions count for this player
      final personalSessionCount = personalSessionsData[data.player.id] ?? 0;

      return AttendanceRankingData(
        playerName: data.playerName,
        initials: _getInitials(data.playerName),
        overallAttendance: overallAttendance,
        trainingAttendance: data.trainingAttendance,
        matchAttendance: data.matchAttendance,
        gymAttendance: data.gymAttendance,
        recoveryAttendance: data.recoveryAttendance,
        personalSessions: personalSessionCount,
        player: data.player,
      );
    }).toList();

    // Sort by overall attendance (descending)
    rankings.sort((a, b) => b.overallAttendance.compareTo(a.overallAttendance));

    return rankings;
  }

  /// Get initials from player name
  String _getInitials(String name) {
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (parts.isNotEmpty) {
      return parts[0].isNotEmpty ? parts[0][0].toUpperCase() : '';
    }
    return '';
  }
}

class PlayerRankingData {
  final Player player;
  final String playerName;
  double? trainingAttendance;
  double? matchAttendance;
  double? gymAttendance;
  double? recoveryAttendance;

  PlayerRankingData({required this.player, required this.playerName});
}

class AttendanceRankingData {
  final String playerName;
  final String initials;
  final double overallAttendance;
  final double? trainingAttendance;
  final double? matchAttendance;
  final double? gymAttendance;
  final double? recoveryAttendance;
  final int personalSessions;
  final Player player;

  AttendanceRankingData({
    required this.playerName,
    required this.initials,
    required this.overallAttendance,
    this.trainingAttendance,
    this.matchAttendance,
    this.gymAttendance,
    this.recoveryAttendance,
    this.personalSessions = 0,
    required this.player,
  });
}
