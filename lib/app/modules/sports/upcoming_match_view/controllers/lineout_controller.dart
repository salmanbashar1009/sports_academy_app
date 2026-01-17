// upcoming_match_controller.dart - Updated controller with formation support
import 'package:bikelog_strive_app/app/core/services/storage_service/storage_service.dart';
import 'package:bikelog_strive_app/app/modules/sports/upcoming_match_view/controllers/upcoming_match_view_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/services/api_services/api_exception.dart';
import '../../../../core/services/api_services/api_service.dart';
import '../../../../core/urls/urls.dart';
import '../views/models/set_lineup_request.dart';
import '../views/widgets/lineout/formation_model.dart';
import '../views/widgets/lineout/lineup_manager.dart';
import '../views/widgets/lineout/player_lineup_models.dart';

// lib/app/modules/sports/upcoming_match_view/controllers/lineout_controller.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../views/widgets/lineout/formation_model.dart';
import '../views/widgets/lineout/lineup_manager.dart';
import '../views/widgets/lineout/player_lineup_models.dart';

// lib/app/modules/sports/upcoming_match_view/controllers/lineout_controller.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../views/widgets/lineout/formation_model.dart';
import '../views/widgets/lineout/lineup_manager.dart';
import '../views/widgets/lineout/player_lineup_models.dart';

// lib/app/modules/sports/upcoming_match_view/controllers/lineout_controller.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../views/widgets/lineout/formation_model.dart';
import '../views/widgets/lineout/lineup_manager.dart';
import '../views/widgets/lineout/player_lineup_models.dart';

// lib/app/modules/sports/upcoming_match_view/controllers/lineout_controller.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../views/widgets/lineout/formation_model.dart';
import '../views/widgets/lineout/lineup_manager.dart';
import '../views/widgets/lineout/player_lineup_models.dart';

class LineoutController extends GetxController {
  // Formation options
  final List<String> formationOptions = const [
    'Select Formation',
    '4-3-3',
    '4-2-3-1',
    '3-5-2',
    '4-4-2',
    '3-3-2-3-3',
    '4-2-2-3-3',
    '3-4-2-3-2',
    'rugby',
    'AFL',
  ];

  // Currently selected formation (display name)
  final selectedFormationType = 'Select Formation'.obs;

  // Formation code mapping
  final Map<String, String> _displayToCode = {
    '4-3-3': 'FORMATION_433',
    '4-2-3-1': 'FORMATION_4231',
    '3-5-2': 'FORMATION_352',
    '4-4-2': 'FORMATION_442',
    '3-3-2-3-3': 'FORMATION_GAA_33233',
    '4-2-2-3-3': 'FORMATION_GAA_42233',
    '3-4-2-3-2': 'FORMATION_GAA_34232',
    'rugby': 'FORMATION_RUGBY_STANDARD',
    'AFL': 'FORMATION_AFL',
  };

  // ── Players & Lineup State ───────────────────────────────────────────────

  /// Unassigned players - using sequential integer keys (0, 1, 2, ...)
  final RxMap<int, LineupPlayer> unassignedPlayers = <int, LineupPlayer>{}.obs;

  /// Available players list (for drag & drop UI if needed)
  final RxList<LineupPlayer> availablePlayers = <LineupPlayer>[].obs;

  /// Players currently on the field
  final RxMap<int, LineupPlayer?> assignedPlayers = <int, LineupPlayer?>{}.obs;

  /// Reserve bench players
  final RxList<LineupPlayer?> reservePlayers = RxList<LineupPlayer?>([null, null, null]);

  // Lineup manager instance
  late LineupManager lineupManager;

  // Sport → pitch image mapping
  final Map<String, String> sportToPitchKey = {
    'soccer': 'soccer',
    'football': 'soccer',
    'rugby': 'rugby',
    'afl': 'australian_football',
    'australian_football': 'australian_football',
    'gaa': 'gaa_football',
    'gaa_football': 'gaa_football',
  };

  final RxString selectedSport = 'soccer'.obs;

  @override
  void onInit() {
    super.onInit();
    selectedFormationType.value = '4-3-3'; // default formation
  }

  void initializeFromMatchData({
    required String sport,
    required List<Map<String, dynamic>> attendanceDetails,
  }) {
    // Set sport & pitch
    final sportKey = sport.toLowerCase().trim();
    selectedSport.value = sportToPitchKey[sportKey] ?? 'soccer';

    // Extract attending players and build unassignedPlayers map with integer keys
    final attending = attendanceDetails.where((p) => p['isAttending'] == true).toList();

    final Map<int, LineupPlayer> playersMap = {};

    for (int i = 0; i < attending.length; i++) {
      final p = attending[i];

      final name = '${p['firstName'] ?? ''} ${p['lastName'] ?? ''}'.trim();

      final player = LineupPlayer(
        userId: p['playerId']?.toString() ?? 'unknown_${i}',
        name: name.isNotEmpty ? name : 'Unknown Player',
        number: i+1,
        imageUrl: 'https://i.pravatar.cc/140?img=${(p['playerId'] ?? i).hashCode % 64}',
      );

      playersMap[i] = player;
    }

    // Update reactive states
    unassignedPlayers.assignAll(playersMap);
    availablePlayers.assignAll(playersMap.values.toList());

    // Initialize lineup manager with current formation
    _initializeLineupManager();
  }


  final isPublishing = false.obs;

  /// Publishes the current lineup to the backend

  Future<bool> publishLineup() async {
    if (isPublishing.value) return false;

    isPublishing.value = true;

    try {
      final matchController = Get.find<UpcomingMatchViewController>();
      final matchId = matchController.matchId.value;

      // final userToken = StorageService().authToken;
      debugPrint("Match ID: $matchId");
      // debugPrint("user token: $userToken");

      if (matchId.isEmpty) {
        Get.snackbar(
          'Error',
          'Match ID is missing. Cannot publish lineup.',
          backgroundColor: Colors.red[700],
          colorText: Colors.white,
        );
        return false;
      }

      // ── NEW: Use model instead of raw map ───────────────────────────────
      final requestModel = SetLineupRequest.fromController(this);

      // Optional: quick validation
      if (requestModel.lineUp.isEmpty && requestModel.reservePlayers.isEmpty) {
        Get.snackbar(
          'Warning',
          'No players assigned to lineup or bench',
          backgroundColor: Colors.orange[800],
          colorText: Colors.white,
        );
        return false;
      }

      final api = ApiService();
      final url = '${Urls.baseUrl}/${Urls.setupLineUp(matchId)}';

      debugPrint('Sending payload:');
      debugPrint(requestModel.toJson().toString());

      final response = await api.patch(
        path: url,
        data: requestModel.toJson(),
        // token: userToken
      );

      if (response != null && response['success'] == true) {
        Get.snackbar(
          'Success',
          response['message'] ?? 'Lineup published successfully!',
          backgroundColor: Colors.green[700],
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
        return true;
      } else {
        throw Exception('Unexpected response from server');
      }
    } catch (e) {
      String message = 'Failed to publish lineup';

      if (e is ApiException) {
        message = e.message ?? 'Server error (${e.statusCode})';
      } else {
        message = e.toString();
      }

      Get.snackbar(
        'Error',
        message,
        backgroundColor: Colors.red[700],
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );

      debugPrint('❌ Publish lineup failed: $e');
      return false;
    } finally {
      isPublishing.value = false;
    }
  }

  Map<String, dynamic> getLineupForApi() {
    final List<Map<String, dynamic>> lineup = [];

    assignedPlayers.forEach((position, player) {
      if (player != null) {
        lineup.add({
          'userId': player.userId,
          'position': position,
        });
      }
    });

    final List<String> reserves = reservePlayers
        .whereType<LineupPlayer>()
        .map((p) => p.userId)
        .toList();

    return {
      'lineUp': lineup,
      'reservePlayers': reserves,
    };
  }


  // Future<bool> publishLineup() async {
  //   if (isPublishing.value) return false;
  //
  //   isPublishing.value = true;
  //
  //   try {
  //     final matchController = Get.find<UpcomingMatchViewController>();
  //     final matchId = matchController.matchId.value;
  //     debugPrint("Match ID: $matchId");
  //
  //     if (matchId.isEmpty) {
  //       Get.snackbar(
  //         'Error',
  //         'Match ID is missing. Cannot publish lineup.',
  //         backgroundColor: Colors.red[700],
  //         colorText: Colors.white,
  //       );
  //       return false;
  //     }
  //
  //     final payload = getLineupForApi();
  //
  //     // Optional: You can add basic validation here if you want
  //     // if (payload['lineUp'].isEmpty && payload['reservePlayers'].isEmpty) {
  //     //   Get.snackbar('Warning', 'No players assigned', ...);
  //     //   return false;
  //     // }
  //
  //     final api = ApiService();
  //     final url = '${Urls.baseUrl}/${Urls.setupLineUp(matchId)}';  // clean & safe
  //
  //
  //     final response = await api.post(
  //       path: url,
  //       data: payload,
  //     );
  //
  //     if (response != null && response['success'] == true) {
  //       Get.snackbar(
  //         'Success',
  //         response['message'] ?? 'Lineup published successfully!',
  //         backgroundColor: Colors.green[700],
  //         colorText: Colors.white,
  //         duration: const Duration(seconds: 3),
  //       );
  //       return true;
  //     } else {
  //       throw Exception('Unexpected response from server');
  //     }
  //   } catch (e) {
  //     String message = 'Failed to publish lineup';
  //
  //     if (e is ApiException) {
  //       message = e.message ?? 'Server error (${e.statusCode})';
  //     } else {
  //       message = e.toString();
  //     }
  //
  //     Get.snackbar(
  //       'Error',
  //       message,
  //       backgroundColor: Colors.red[700],
  //       colorText: Colors.white,
  //       duration: const Duration(seconds: 4),
  //     );
  //
  //     debugPrint('❌ Publish lineup failed: $e');
  //     return false;
  //   } finally {
  //     isPublishing.value = false;
  //   }
  // }

  // Map<String, dynamic> getLineupForApi() {
  //   final List<Map<String, dynamic>> lineup = [];
  //
  //   assignedPlayers.forEach((position, player) {
  //     if (player != null) {
  //       lineup.add({
  //         "userId": player.userId,
  //         "position": position,
  //       });
  //     }
  //   });
  //
  //   // Add reserve players userIds (only non-null ones, in order of slots)
  //   final List<String> reserveUserIds = reservePlayers
  //       .whereType<LineupPlayer>()
  //       .map((player) => player.userId)
  //       .toList();
  //
  //   return {
  //     "lineUp": lineup,
  //     "reservePlayers": reserveUserIds,
  //   };
  // }

  void changeFormation(String newFormation) {
    if (newFormation == 'Select Formation' || newFormation == selectedFormationType.value) {
      return;
    }

    selectedFormationType.value = newFormation;
    _initializeLineupManager(); // Rebuild lineup manager for new formation
  }

  void _initializeLineupManager() {
    final code = _displayToCode[selectedFormationType.value] ?? 'FORMATION_433';
    final formation = FormationFactory.getFormation(code);

    lineupManager = LineupManager(
      assignedPlayers: {for (int i = 1; i <= formation.playerCount; i++) i: null},
      reservePlayers: [null, null, null],
      positionNames: formation.positionNames,
      availablePlayers: availablePlayers, // still passing the list for compatibility
    );

    // Keep reactive variables in sync with LineupManager
    lineupManager.addListener(() {
      assignedPlayers.assignAll(lineupManager.assignedPlayers);
      reservePlayers.assignAll(lineupManager.reservePlayers);
    });

    // Initial sync
    assignedPlayers.assignAll(lineupManager.assignedPlayers);
    reservePlayers.assignAll(lineupManager.reservePlayers);
  }

  String getCurrentFormationCode() {
    return _displayToCode[selectedFormationType.value] ?? 'FORMATION_433';
  }

  String getPitchImagePath() {
    return 'assets/game_pitch/${selectedSport.value}.png';
  }

  /// Helper: Get total unassigned players count
  int get unassignedCount => unassignedPlayers.length;

  @override
  void onClose() {
    lineupManager.dispose();
    super.onClose();
  }
}






