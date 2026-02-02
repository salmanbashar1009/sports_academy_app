// lib/app/modules/sports/upcoming_match_view/controllers/lineout_controller.dart
import 'dart:async';
import 'dart:convert';
import 'package:bikelog_strive_app/app/modules/sports/upcoming_match_view/controllers/upcoming_match_view_controller.dart';
import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:collection/collection.dart'; // Added for firstWhereOrNull
import '../../../../core/services/api_services/api_service.dart';
import '../../../../core/urls/urls.dart';
import '../views/widgets/lineout/formation_model.dart';
import '../views/widgets/lineout/lineup_manager.dart';
import '../views/widgets/lineout/player_lineup_models.dart';

class LineoutController extends GetxController {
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

  // Formation options based on selected sport
  List<String> get formationOptions {
    switch (selectedSport.value) {
      case 'soccer':
        return const [
          'Select Formation',
          '4-3-3',
          '4-4-2',
          '3-5-2',
          '4-2-3-1',
        ];
      case 'rugby':
        return const [
          'Select Formation',
          'rugby',
        ];
      case 'gaa_football':
        return const [
          'Select Formation',
          '3-3-2-3-3',
          '4-2-2-3-3',
        ];
      case 'austraillian_football':
        return const [
          'Select Formation',
          'AFL',
          '3-4-2-3-2',
        ];
      default:
        return const [
          'Select Formation',
          '4-3-3',
          '4-4-2',
          '3-5-2',
          '4-2-3-1',
        ];
    }
  }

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

  // Role & states
  final isEditable = false.obs;
  final isLoading = true.obs;
  final isPublishing = false.obs;

  final storage = const FlutterSecureStorage();

  Timer? _pollingTimer;

  @override
  void onInit() {
    super.onInit();
    
    // Bind selectedSport to UpcomingMatchViewController.sport if it exists
    try {
      final matchController = Get.find<UpcomingMatchViewController>();
      ever(matchController.sport, (String sportValue) {
        final newSport = sportToPitchKey[sportValue.toLowerCase().trim()] ?? 'soccer';
        if (selectedSport.value != newSport) {
          selectedSport.value = newSport;
          _validateCurrentFormation();
        }
        debugPrint('🎯 LineoutController: Sport updated to ${selectedSport.value} from ${sportValue}');
      });
      // Initial value
      if (matchController.sport.value.isNotEmpty) {
        selectedSport.value = sportToPitchKey[matchController.sport.value.toLowerCase().trim()] ?? 'soccer';
        _validateCurrentFormation();
      }
    } catch (e) {
      debugPrint('LineoutController: UpcomingMatchViewController not found yet');
    }
  }

  void _validateCurrentFormation() {
    final options = formationOptions;
    
    // If current selection is "Select Formation" or not in the options for this sport
    if (selectedFormationType.value == 'Select Formation' || !options.contains(selectedFormationType.value)) {
      debugPrint('⚠️ Adjusting formation for ${selectedSport.value}');
      
      // Default to the first actual formation option (index 1) if available, otherwise "Select Formation"
      if (options.length > 1) {
        selectedFormationType.value = options[1];
      } else {
        selectedFormationType.value = options[0];
      }
      
      // Since the formation changed, clear any saved code so the manager re-initializes
      savedFormationCode.value = '';
    }
  }

  Future<void> initializeFromMatchData({
    required String sport,
    required List<Map<String, dynamic>> attendanceDetails,
    required String matchId,
  }) async {
    isLoading.value = true;

    try {
      final sportKey = sport.toLowerCase().trim();
      selectedSport.value = sportToPitchKey[sportKey] ?? 'soccer';
      
      // Before initializing manager, make sure we have a valid formation for this sport
      _validateCurrentFormation();

      debugPrint('🏟️ Pitch sport determination: Match($sport) -> Result: ${selectedSport.value}');

      // ────────────────────────────────────────────────────────────────
      //    FILTER: Only attending players are available for lineup
      // ────────────────────────────────────────────────────────────────
      final attendingDetails = attendanceDetails.where((p) {
        final isAttending = p['isAttending'] == true;
        if (!isAttending) {
          debugPrint("Excluded non-attending player: ${p['firstName']} ${p['lastName'] ?? ''} (id: ${p['playerId']})");
        }
        return isAttending;
      }).toList();

      // Sort by userId for stable order across devices
      attendingDetails.sort((a, b) {
        final idA = a['playerId']?.toString() ?? '';
        final idB = b['playerId']?.toString() ?? '';
        return idA.compareTo(idB);
      });

      final List<LineupPlayer> allPlayers = [];
      for (int i = 0; i < attendingDetails.length; i++) {
        final p = attendingDetails[i];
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
      debugPrint("Available (attending) players loaded: ${availablePlayers.length}");

      // 2. Initialize manager AFTER availablePlayers is populated
      _initializeLineupManager();

      final role = await storage.read(key: 'role');
      isEditable.value = role?.toLowerCase() == 'admin' || role?.toLowerCase() == 'coach';

      if (matchId.isNotEmpty) {
        await loadSavedLineup(matchId);
        if (!isEditable.value) {
          _startPolling(matchId);
        }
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

  Future<void> loadSavedLineup(String matchId) async {
    try {
      final api = ApiService();
      final response = await api.get<Map<String, dynamic>>(path: '/matchSession/$matchId');
      if (response == null || response['success'] != true) return;

      final data = response['data'] as Map<String, dynamic>? ?? {};

      // ── 1. Formation handling ──────────────────────────────────────────────
      final backendFormation = data['formation'] as String?;
      final previousFormation = savedFormationCode.value;

      // If we have a backend formation, use it
      if (backendFormation != null && backendFormation.isNotEmpty) {
        if (backendFormation != previousFormation) {
          debugPrint("Formation loaded from backend: $backendFormation");
          savedFormationCode.value = backendFormation;

          final reverseMap = _displayToCode.map((k, v) => MapEntry(v, k));
          selectedFormationType.value = reverseMap[backendFormation] ?? '4-3-3';
          
          // Ensure it's valid for current sport
          _validateCurrentFormation();

          // Re-create manager with new formation
          _initializeLineupManager();
        }
      } else {
         // If backend has no formation, ensure we have a valid default for the sport
         _validateCurrentFormation();
      }

      // ── 2. Load field positions ────────────────────────────────────────────
      final lineupList = (data['lineUp'] as List? ?? data['playerMatchup'] as List? ?? [])
          .cast<Map<String, dynamic>>();

      for (final entry in lineupList) {
        final pos = (entry['position'] as num?)?.toInt();
        if (pos == null || pos < 1) continue;

        final userId = _extractUserId(entry['userId']);
        if (userId.isEmpty) {
          debugPrint("Invalid userId for position $pos");
          continue;
        }

        final player = availablePlayers.firstWhereOrNull((p) => p.userId == userId);
        if (player != null) {
          debugPrint("Assigning ${player.name} (id: $userId) to position $pos");
          lineupManager.assignPlayerToPosition(pos, player);
        } else {
          debugPrint("Player NOT FOUND in availablePlayers for userId: $userId (pos $pos)");
        }
      }

      // ── 3. Load reserves ───────────────────────────────────────────────────
      final reservesList = (data['reservePlayers'] as List? ?? []).cast<dynamic>();

      for (int i = 0; i < reservesList.length && i < reservePlayers.length; i++) {
        final userId = _extractUserId(reservesList[i]);
        if (userId.isEmpty) continue;

        final player = availablePlayers.firstWhereOrNull((p) => p.userId == userId);
        if (player != null) {
          debugPrint("Assigning reserve: ${player.name} (id: $userId) at bench index $i");
          lineupManager.assignPlayerToReserve(i, player);
        } else {
          debugPrint("Reserve player NOT FOUND: userId $userId");
        }
      }

      // ── 4. Force sync to observables (important after bulk assigns) ────────
      assignedPlayers.assignAll(lineupManager.assignedPlayers);
      reservePlayers.assignAll(lineupManager.reservePlayers);
      unassignedPlayers.assignAll(lineupManager.unassignedPlayers);

      debugPrint("Loaded lineup: ${assignedPlayers.length} on field, ${reservePlayers.whereType<LineupPlayer>().length} reserves");
    } catch (e, st) {
      debugPrint('loadSavedLineup failed: $e');
      debugPrint('Stack trace: $st');
    }
  }

  String _extractUserId(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is Map) {
      return (value['_id'] ?? value['id'] ?? value['userId'] ?? '').toString();
    }
    return value.toString();
  }

  void _startPolling(String matchId) {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 15), (_) async {
      await loadSavedLineup(matchId);
    });
  }

  Future<bool> publishLineup() async {
    if (!isEditable.value || isPublishing.value) return false;
    isPublishing.value = true;

    // Declare it here so it's visible in catch too
    UpcomingMatchViewController? matchController;

    try {
      matchController = Get.find<UpcomingMatchViewController>();
      final matchId = matchController.matchId.value;
      if (matchId.isEmpty) {
        Get.snackbar('Error', 'Match ID is missing');
        return false;
      }

      final currentFormationCode = getCurrentFormationCode();

      final payload = {
        ...getLineupForApi(),
        'formation': currentFormationCode,
      };

      // ── Logging of the request body (player id + position pairs) ─────────────
      debugPrint('┌───────────────────────────────────────────────────────');
      debugPrint('│          PUBLISH LINEUP - REQUEST PAYLOAD              ');
      debugPrint('├───────────────────────────────────────────────────────');
      debugPrint('│ Match ID     : $matchId');
      debugPrint('│ Formation    : $currentFormationCode');
      debugPrint('│');

      final lineup = payload['lineUp'] as List<dynamic>? ?? [];
      if (lineup.isEmpty) {
        debugPrint('│ ⚠️  No players assigned on field');
      } else {
        debugPrint('│ Field Players (${lineup.length}):');
        for (final entry in lineup) {
          final pos = entry['position'] as int?;
          final uid = entry['userId'] as String?;
          debugPrint('│   • Position $pos  ←  $uid');
        }
      }

      final reserves = payload['reservePlayers'] as List<dynamic>? ?? [];
      if (reserves.isEmpty) {
        debugPrint('│ ⚠️  No reserve players');
      } else {
        debugPrint('│ Reserves (${reserves.length}):');
        for (int i = 0; i < reserves.length; i++) {
          final uid = reserves[i] as String?;
          debugPrint('│   • Bench #${i + 1}  ←  $uid');
        }
      }

      debugPrint('│');
      debugPrint('│ Full JSON: ${jsonEncode(payload)}');
      debugPrint('└───────────────────────────────────────────────────────');

      final api = ApiService();
      final url = Urls.setupLineUp(matchId);

      final response = await api.patch<Map<String, dynamic>>(
        path: url,
        data: payload,
      );

      if (response != null && response['success'] == true) {
        Get.snackbar('Success', response['message'] ?? 'Lineup published');
        await loadSavedLineup(matchId);
        matchController.fetchMatchDetails();
        return true;
      } else {
        final errorMsg = response?['message'] ?? 'Unknown error';
        throw Exception('Publish failed: $errorMsg');
      }
    } catch (e, stack) {
      debugPrint('Publish lineup failed: $e');
      debugPrint('Stack: $stack');

      String msg = 'Failed to publish lineup';
      if (e is dio.DioException && e.response?.data is Map) {
        final data = e.response!.data as Map;
        msg += ': ${data['message'] ?? 'Server error ${e.response?.statusCode}'}';
      } else {
        msg += ': $e';
      }

      Get.snackbar('Error', msg, duration: const Duration(seconds: 5));

      // Safe access – only call if we successfully found the controller
      if (matchController != null) {
        await loadSavedLineup(matchController.matchId.value);
      }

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
    // Priority: Saved code from backend > Current selection from dropdown
    if (savedFormationCode.value.isNotEmpty) {
      return savedFormationCode.value;
    }
    
    final code = _displayToCode[selectedFormationType.value];
    if (code != null) return code;
    
    // Final fallback based on sport
    switch (selectedSport.value) {
      case 'rugby': return 'FORMATION_RUGBY_STANDARD';
      case 'gaa_football': return 'FORMATION_GAA_33233';
      case 'austraillian_football': return 'FORMATION_AFL';
      default: return 'FORMATION_433';
    }
  }

  String getPitchImagePath() {
    return 'assets/game_pitch/${selectedSport.value}.png';
  }

  void changeFormation(String newFormation) {
    if (newFormation == 'Select Formation' || newFormation == selectedFormationType.value) return;
    
    selectedFormationType.value = newFormation;
    // VERY IMPORTANT: Clear the saved code when user changes formation manually
    // so the UI and Manager use the new selected formation immediately.
    savedFormationCode.value = ''; 
    
    debugPrint('🔄 Formation changed manually to: $newFormation');
    _initializeLineupManager();
  }

  @override
  void onClose() {
    _pollingTimer?.cancel();
    if (lineupManager != null) {
      lineupManager.dispose();
    }
    super.onClose();
  }
}
