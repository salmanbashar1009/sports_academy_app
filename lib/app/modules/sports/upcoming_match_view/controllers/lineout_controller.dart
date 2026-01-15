// upcoming_match_controller.dart - Updated controller with formation support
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

  Map<String, dynamic> getLineupForApi() {
    final List<Map<String, dynamic>> lineup = [];

    assignedPlayers.forEach((position, player) {
      if (player != null) {
        lineup.add({
          "userId": player.userId,
          "position": position,
        });
      }
    });

    return {
      "lineUp": lineup,
    };
  }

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


// class LineoutController extends GetxController {
//   // Formation related
//   final soccerFormationOptions = const [
//     'Select Formation',
//     '4-3-3',
//     '4-2-3-1',
//     '3-5-2',
//     '4-4-2',
//     '3-3-2-3-3',
//     '4-2-2-3-3',
//     '3-4-2-3-2',
//     'rugby',
//     'AFL',
//   ];
//
//   final selectedFormationType = RxString('Select Formation');
//
//   // ── Players / Attendance ───────────────────────────────────────────────
//   // Raw attending players data (recommended to keep)
//   final RxList<Map<String, dynamic>> attendingPlayersData = <Map<String, dynamic>>[].obs;
//
//   // Ready-to-use LineupPlayer objects for the formation screen
//   final RxList<LineupPlayer> availablePlayers = <LineupPlayer>[].obs;
//
//   /// Call this when attendance data is loaded/fetched
//   void setAttendingPlayers(List<Map<String, dynamic>> attendanceDetails) {
//     // 1. Store raw attending players data
//     final attending = attendanceDetails
//         .where((p) => p['isAttending'] == true)
//         .toList();
//
//     attendingPlayersData.assignAll(attending);
//
//     // 2. Convert to LineupPlayer format for UI/formation
//     final lineupPlayers = _convertToLineupPlayers(attending);
//
//     availablePlayers.assignAll(lineupPlayers);
//
//     debugPrint(
//       'Attendance → ${attending.length} attending players loaded '
//           '(total: ${attendanceDetails.length})',
//     );
//   }
//
//   List<LineupPlayer> _convertToLineupPlayers(List<Map<String, dynamic>> attending) {
//     return attending.map((attendance) {
//       final firstName = attendance['firstName'] ?? '';
//       final lastName = attendance['lastName'] ?? '';
//       final playerName = '$firstName ${lastName.isNotEmpty ? lastName : ''}'.trim();
//
//       return LineupPlayer(
//         name: playerName.isNotEmpty ? playerName : 'Player',
//         number: 0, // will be assigned later in formation
//         imageUrl:
//         'https://i.pravatar.cc/150?img=${attendance['playerId'].hashCode % 32}',
//       );
//     }).toList();
//   }
//
//   /// Change formation
//   void changeFormation(String? formation) {
//     if (formation != null && formation != 'Select Formation') {
//       selectedFormationType.value = formation;
//       debugPrint('Formation changed to: $formation');
//     } else if (formation == 'Select Formation') {
//       selectedFormationType.value = 'Select Formation';
//     }
//   }
//
//   @override
//   void onInit() {
//     super.onInit();
//     selectedFormationType.value = soccerFormationOptions[1]; // '4-3-3'
//   }
// }



/*
List<String> getFormationOptions(String sportName) {
  switch(sportName){
  case 'soccer':
   return soccerFormationOptions;
  case 'australianfootball':
   return australianFootballFormationOptions;
  case 'gaafootball':
   return gaaFootballFormationOptions;
  case 'rugby':
   return rugbyFormationOptions;
  }
}
*/