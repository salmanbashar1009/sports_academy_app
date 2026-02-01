// lib/app/modules/sports/upcoming_match_view/controllers/lineout_controller.dart
import 'package:bikelog_strive_app/app/modules/sports/upcoming_match_view/controllers/upcoming_match_view_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_services/api_service.dart';
import '../../../../core/urls/urls.dart';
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
  final RxMap<int, LineupPlayer> unassignedPlayers = <int, LineupPlayer>{}.obs;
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
      // 1. Determine sport from Storage first (as requested), fallback to match sport
      final storedSport = await storage.read(key: 'sport');
      final sportKey = (storedSport ?? sport).toLowerCase().trim();
      
      debugPrint('🏟️ Pitch sport determination: Storage($storedSport) | Match($sport) -> Result: $sportKey');
      
      selectedSport.value = sportToPitchKey[sportKey] ?? 'soccer';

      // 2. Initialize lineup manager
      _initializeLineupManager();

      // 3. Process attendance
      final attending = attendanceDetails.where((p) => p['isAttending'] == true).toList();
      final Map<int, LineupPlayer> playersMap = {};

      for (int i = 0; i < attending.length; i++) {
        final p = attending[i];
        final name = '${p['firstName'] ?? ''} ${p['lastName'] ?? ''}'.trim();

        final player = LineupPlayer(
          userId: p['playerId']?.toString() ?? 'unknown_$i',
          name: name.isNotEmpty ? name : 'Unknown Player',
          number: i + 1,
          imageUrl: 'https://i.pravatar.cc/140?img=${(p['playerId'] ?? i).hashCode % 64}',
        );

        playersMap[i] = player;
      }

      unassignedPlayers.assignAll(playersMap);
      availablePlayers.assignAll(playersMap.values.toList());

      // 4. Role check
      final role = await storage.read(key: 'role');
      isEditable.value = role?.toLowerCase() == 'admin' || role?.toLowerCase() == 'coach';

      // 5. Load saved lineup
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

    lineupManager.addListener(() {
      assignedPlayers.assignAll(lineupManager.assignedPlayers);
      reservePlayers.assignAll(lineupManager.reservePlayers);
    });

    assignedPlayers.assignAll(lineupManager.assignedPlayers);
    reservePlayers.assignAll(lineupManager.reservePlayers);
  }

  Future<void> _loadSavedLineup(String matchId) async {
    try {
      final api = ApiService();
      final url = '/matchSession/$matchId'; 

      final response = await api.get(path: url);

      if (response == null || response['success'] != true) return;

      final data = response['data'] as Map<String, dynamic>;

      final backendFormation = data['formation'] as String?;
      if (backendFormation != null && _displayToCode.values.contains(backendFormation)) {
        final entry = _displayToCode.entries.firstWhere((e) => e.value == backendFormation);
        selectedFormationType.value = entry.key;
        savedFormationCode.value = backendFormation;
        _initializeLineupManager();
      }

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

      final payload = {
        ...getLineupForApi(),
        'formation': getCurrentFormationCode(),
      };

      final api = ApiService();
      final url = '/matchSession/$matchId'; 

      final response = await api.patch(path: url, data: payload);

      if (response != null && response['success'] == true) {
        Get.snackbar('Success', response['message'] ?? 'Lineup published');
        await _loadSavedLineup(matchId); 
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