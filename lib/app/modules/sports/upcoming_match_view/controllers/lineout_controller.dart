// lib/app/modules/sports/upcoming_match_view/controllers/lineout_controller.dart
import 'dart:convert';
import 'package:bikelog_strive_app/app/modules/sports/upcoming_match_view/controllers/upcoming_match_view_controller.dart';
import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:collection/collection.dart'; // Added for firstWhereOrNull
import '../../../../core/services/api_services/api_service.dart';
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

  final selectedFormationType = 'Select Formation'.obs;
  final savedFormationCode = ''.obs;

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
  final RxList<LineupPlayer> unassignedPlayers = <LineupPlayer>[].obs;
  final RxList<LineupPlayer> availablePlayers = <LineupPlayer>[].obs;
  final RxMap<int, LineupPlayer?> assignedPlayers = <int, LineupPlayer?>{}.obs;
  final RxList<LineupPlayer?> reservePlayers = RxList<LineupPlayer?>([null, null, null]);

  late LineupManager lineupManager;

  // Mapping for pitch images based on sport name
  final Map<String, String> sportToPitchKey = {
    'soccer': 'soccer',
    'football': 'soccer',
    'rugby': 'rugby',
    'afl': 'austraillian_football',
    'australian football': 'austraillian_football',
    'austraillian football': 'austraillian_football',
    'gaa': 'gaa_football',
    'gaelic': 'gaa_football',
    'gaa football': 'gaa_football',
    'hurling': 'gaa_football',
  };

  final RxString selectedSport = 'soccer'.obs;

  // Role & states
  final isEditable = false.obs;
  final isLoading = true.obs;           
  final isPublishing = false.obs;

  final storage = const FlutterSecureStorage();

  @override
  void onInit() {
    super.onInit();
    selectedFormationType.value = '4-3-3'; // default fallback
  }

  Future<void> initializeFromMatchData({
    required String sport,
    required List<Map<String, dynamic>> attendanceDetails,
    required String matchId,
  }) async {
    isLoading.value = true;

    try {
      final storedSport = await storage.read(key: 'sport');
      final sportKey = (storedSport ?? sport).toLowerCase().trim();
      
      debugPrint('🏟️ Pitch sport determination: Storage($storedSport) | Match($sport) -> Result: $sportKey');
      
      selectedSport.value = sportToPitchKey[sportKey] ?? 'soccer';

      // 1. Prepare available players from ALL match participants to ensure lineup consistency.
      // We sort by userId to ensure that player numbering (1, 2, 3...) is stable across all devices.
      final sortedDetails = List<Map<String, dynamic>>.from(attendanceDetails);
      sortedDetails.sort((a, b) {
        final idA = a['playerId']?.toString() ?? '';
        final idB = b['playerId']?.toString() ?? '';
        return idA.compareTo(idB);
      });

      final List<LineupPlayer> allPlayers = [];
      for (int i = 0; i < sortedDetails.length; i++) {
        final p = sortedDetails[i];
        final name = '${p['firstName'] ?? ''} ${p['lastName'] ?? ''}'.trim();
        final userId = p['playerId']?.toString() ?? 'unknown_$i';

        allPlayers.add(LineupPlayer(
          userId: userId,
          name: name.isNotEmpty ? name : 'Unknown Player',
          number: i + 1,
          imageUrl: 'https://i.pravatar.cc/140?img=${userId.hashCode % 64}',
        ));
      }

      availablePlayers.assignAll(allPlayers);

      // 2. Initialize manager AFTER availablePlayers is populated
      _initializeLineupManager();

      final role = await storage.read(key: 'role');
      isEditable.value = role?.toLowerCase() == 'admin' || role?.toLowerCase() == 'coach';

      if (matchId.isNotEmpty) {
        await _loadSavedLineup(matchId);
      }
    } catch (e) {
      debugPrint('initializeFromMatchData error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _initializeLineupManager() {
    final code = getCurrentFormationCode();
    final formation = FormationFactory.getFormation(code);

    lineupManager = LineupManager(
      assignedPlayers: {for (int i = 1; i <= formation.playerCount; i++) i: null},
      reservePlayers: [null, null, null],
      availablePlayers: availablePlayers,
      positionNames: formation.positionNames,
    );

    // Sync manager state with Rx observables for UI reactivity
    lineupManager.addListener(() {
      assignedPlayers.assignAll(lineupManager.assignedPlayers);
      reservePlayers.assignAll(lineupManager.reservePlayers);
      unassignedPlayers.assignAll(lineupManager.unassignedPlayers);
    });

    assignedPlayers.assignAll(lineupManager.assignedPlayers);
    reservePlayers.assignAll(lineupManager.reservePlayers);
    unassignedPlayers.assignAll(lineupManager.unassignedPlayers);
  }

  Future<void> _loadSavedLineup(String matchId) async {
    try {
      final api = ApiService();
      final url = '/matchSession/$matchId'; 

      final response = await api.get<Map<String, dynamic>>(path: url);
      if (response == null || response['success'] != true) return;

      final data = (response['data'] ?? response) as Map<String, dynamic>;

      // Load Formation
      final backendFormation = data['formation'] as String?;
      if (backendFormation != null && _displayToCode.values.contains(backendFormation)) {
        final entry = _displayToCode.entries.firstWhereOrNull((e) => e.value == backendFormation);
        if (entry != null) {
          selectedFormationType.value = entry.key;
          savedFormationCode.value = backendFormation;
          _initializeLineupManager(); // Re-init manager with new formation slots
        }
      }

      // Load Field Positions
      final lineupList = data['lineUp'] as List<dynamic>? ?? data['playerMatchup'] as List<dynamic>? ?? [];
      for (final entry in lineupList) {
        final pos = entry['position'] as int?;
        final userIdData = entry['userId'];
        
        if (pos == null || userIdData == null) continue;

        String userId = '';
        if (userIdData is Map) {
          userId = userIdData['_id']?.toString() ?? userIdData['id']?.toString() ?? '';
        } else {
          userId = userIdData.toString();
        }

        final player = availablePlayers.firstWhereOrNull((p) => p.userId == userId);
        if (player != null) {
          lineupManager.assignPlayerToPosition(pos, player);
        }
      }

      // Load Reserves
      final reservesFromApi = data['reservePlayers'] as List<dynamic>? ?? [];
      for (int i = 0; i < reservesFromApi.length && i < 3; i++) {
        final res = reservesFromApi[i];
        String userId = '';
        if (res is Map) {
          userId = (res['_id'] ?? res['id'])?.toString() ?? '';
        } else {
          userId = res?.toString() ?? '';
        }

        if (userId.isEmpty) continue;

        final player = availablePlayers.firstWhereOrNull((p) => p.userId == userId);
        if (player != null) {
          lineupManager.assignPlayerToReserve(i, player);
        }
      }
    } catch (e) {
      debugPrint('Failed to load saved lineup: $e');
    }
  }

  Future<bool> publishLineup() async {
    if (!isEditable.value || isPublishing.value) return false;

    isPublishing.value = true;

    try {
      final matchController = Get.find<UpcomingMatchViewController>();
      final matchId = matchController.matchId.value;

      if (matchId.isEmpty) {
        Get.snackbar('Error', 'Match ID is missing');
        return false;
      }

      final lineupData = {
        ...getLineupForApi(),
        'formation': getCurrentFormationCode(),
      };

      final api = ApiService();
      final url = '/matchSession/$matchId'; 

      final formData = dio.FormData.fromMap({
        'data': jsonEncode(lineupData),
      });

      final response = await api.patch<Map<String, dynamic>>(path: url, data: formData);

      if (response != null && response['success'] == true) {
        Get.snackbar('Success', response['message'] ?? 'Lineup published');
        await _loadSavedLineup(matchId); 
        
        // Refresh parent controller to sync other tabs (e.g. Attendance list badges)
        if (Get.isRegistered<UpcomingMatchViewController>()) {
          Get.find<UpcomingMatchViewController>().fetchMatchDetails();
        }
        return true;
      }

      throw Exception('Unexpected response');
    } catch (e) {
      Get.snackbar('Error', 'Failed to publish lineup: $e');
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

  String getCurrentFormationCode() {
    return savedFormationCode.value.isNotEmpty
        ? savedFormationCode.value
        : _displayToCode[selectedFormationType.value] ?? 'FORMATION_433';
  }

  String getPitchImagePath() {
    return 'assets/game_pitch/${selectedSport.value}.png';
  }

  void changeFormation(String newFormation) {
    if (newFormation == 'Select Formation' || newFormation == selectedFormationType.value) return;
    selectedFormationType.value = newFormation;
    savedFormationCode.value = '';
    _initializeLineupManager();
  }

  @override
  void onClose() {
    lineupManager.dispose();
    super.onClose();
  }
}
