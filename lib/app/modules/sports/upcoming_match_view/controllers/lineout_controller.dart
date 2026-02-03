// lib/app/modules/sports/upcoming_match_view/controllers/lineout_controller.dart
import 'dart:async';

import 'package:bikelog_strive_app/app/modules/sports/upcoming_match_view/controllers/upcoming_match_view_controller.dart';
import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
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

    if (selectedFormationType.value == 'Select Formation' || !options.contains(selectedFormationType.value)) {
      debugPrint('⚠️ Adjusting formation for ${selectedSport.value}');

      if (options.length > 1) {
        selectedFormationType.value = options[1];
      } else {
        selectedFormationType.value = options[0];
      }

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
      _validateCurrentFormation();

      debugPrint('🏟️ Pitch sport: $sport → ${selectedSport.value}');

      // STEP 1: Create empty manager first
      _initializeLineupManager();

      // STEP 2: Load backend lineup FIRST (authoritative source)
      if (matchId.isNotEmpty) {
        await loadSavedLineup(matchId);
      }

      // STEP 3: Apply fallback assignments from attendanceDetails
      //         ONLY for positions that are STILL EMPTY after backend load
      final attendingDetails = attendanceDetails.where((p) => p['isAttending'] == true).toList();

      int numberCounter = 1;
      for (final p in attendingDetails) {
        final userId = p['playerId']?.toString() ?? 'unknown_$numberCounter';
        final lineupPosRaw = p['lineupPosition'];

        if (lineupPosRaw == null) continue;

        final pos = int.tryParse(lineupPosRaw.toString());
        if (pos == null || pos < 1) continue;

        // Skip if already occupied by backend
        if (lineupManager.assignedPlayers[pos] != null) {
          debugPrint("Position $pos already set by backend → skipping attendance fallback");
          continue;
        }

        final name = '${p['firstName'] ?? ''} ${p['lastName'] ?? ''}'.trim();
        final player = LineupPlayer(
          userId: userId,
          name: name.isNotEmpty ? name : 'Unknown Player',
          number: numberCounter++,
          imageUrl: 'https://i.pravatar.cc/140?img=${userId.hashCode % 64}',
        );

        if (lineupManager.assignedPlayers.containsKey(pos)) {
          lineupManager.assignPlayerToPosition(pos, player);
          debugPrint("Fallback assign from attendance: ${player.name} → position $pos");
        }
      }

      // STEP 4: Remaining attending players (no position & not assigned) → unassigned list
      final assignedUserIds = lineupManager.assignedPlayers.values
          .whereType<LineupPlayer>()
          .map((p) => p.userId)
          .toSet();

      final unassigned = attendingDetails
          .where((p) {
        final uid = p['playerId']?.toString();
        return uid != null && !assignedUserIds.contains(uid);
      })
          .map((p) {
        final name = '${p['firstName'] ?? ''} ${p['lastName'] ?? ''}'.trim();
        final userId = p['playerId']?.toString() ?? 'unknown';
        return LineupPlayer(
          userId: userId,
          name: name.isNotEmpty ? name : 'Unknown',
          number: numberCounter++,
          imageUrl: 'https://i.pravatar.cc/140?img=${userId.hashCode % 64}',
        );
      })
          .toList();

      availablePlayers.assignAll(unassigned);
      debugPrint("Final unassigned count: ${availablePlayers.length}");

      // Force UI sync
      assignedPlayers.assignAll(lineupManager.assignedPlayers);
      reservePlayers.assignAll(lineupManager.reservePlayers);
      unassignedPlayers.assignAll(lineupManager.unassignedPlayers);

      // Role & polling
      final role = await storage.read(key: 'role');
      isEditable.value = role?.toLowerCase() == 'admin' || role?.toLowerCase() == 'coach';

      if (matchId.isNotEmpty && !isEditable.value) {
        _startPolling(matchId);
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

      // ── Formation handling ──────────────────────────────────────────────
      final backendFormation = data['formation'] as String? ?? savedFormationCode.value;

      final bool formationChanged = backendFormation != savedFormationCode.value &&
          backendFormation.isNotEmpty;

      if (formationChanged) {
        debugPrint("Formation changed from $savedFormationCode → $backendFormation");
        savedFormationCode.value = backendFormation;

        final reverseMap = _displayToCode.map((k, v) => MapEntry(v, k));
        selectedFormationType.value = reverseMap[backendFormation] ?? selectedFormationType.value;

        _validateCurrentFormation();
        _initializeLineupManager(); // only recreate if formation actually changed
      } else {
        debugPrint("Formation unchanged: $backendFormation");
      }

      // ── Load field positions ────────────────────────────────────────────
      final lineupList = (data['lineUp'] as List? ?? data['playerMatchup'] as List? ?? [])
          .cast<Map<String, dynamic>>();

      int assignedCount = 0;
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
          lineupManager.assignPlayerToPosition(pos, player);
          assignedCount++;
          debugPrint("Backend assign: ${player.name} (id: $userId) → position $pos");
        } else {
          debugPrint("Backend player NOT FOUND in availablePlayers: $userId (pos $pos)");
        }
      }

      // ── Load reserves ───────────────────────────────────────────────────
      final reservesList = (data['reservePlayers'] as List? ?? []).cast<dynamic>();

      int reserveCount = 0;
      for (int i = 0; i < reservesList.length && i < reservePlayers.length; i++) {
        final userId = _extractUserId(reservesList[i]);
        if (userId.isEmpty) continue;

        final player = availablePlayers.firstWhereOrNull((p) => p.userId == userId);
        if (player != null) {
          lineupManager.assignPlayerToReserve(i, player);
          reserveCount++;
          debugPrint("Backend reserve: ${player.name} (id: $userId) at bench $i");
        } else {
          debugPrint("Backend reserve player NOT FOUND: $userId");
        }
      }

      // Force sync after bulk operations
      assignedPlayers.assignAll(lineupManager.assignedPlayers);
      reservePlayers.assignAll(lineupManager.reservePlayers);
      unassignedPlayers.assignAll(lineupManager.unassignedPlayers);

      // Update snapshot after loading
      lineupManager.updateSnapshot();

      debugPrint("Backend lineup loaded → Field: $assignedCount players, Reserves: $reserveCount");
    } catch (e, st) {
      debugPrint('loadSavedLineup failed: $e');
      debugPrint('Stack: $st');
    } finally {
      update(); // Force GetX refresh
    }
  }

  String _extractUserId(dynamic value) {
    if (value == null) return '';
    if (value is String) return value.trim();
    if (value is Map) {
      return (value['_id'] ?? value['id'] ?? value['userId'] ?? '').toString().trim();
    }
    return value.toString().trim();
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

      // ── Logging ─────────────────────────────────────────────────────────
      debugPrint('┌───────────────────────────────────────────────────────');
      debugPrint('│ PUBLISH LINEUP - REQUEST PAYLOAD');
      debugPrint('├───────────────────────────────────────────────────────');
      debugPrint('│ Match ID     : $matchId');
      debugPrint('│ Formation    : $currentFormationCode');
      debugPrint('│ Field Players (${(payload['lineUp'] as List?)?.length ?? 0}):');
      for (final e in (payload['lineUp'] as List?) ?? []) {
        debugPrint('│   • Pos ${(e as Map)['position']} ← ${(e)['userId']}');
      }
      debugPrint('│ Reserves (${(payload['reservePlayers'] as List?)?.length ?? 0}): ${(payload['reservePlayers'] as List?)?.join(', ') ?? 'none'}');
      debugPrint('└───────────────────────────────────────────────────────');

      final api = ApiService();
      final url = Urls.setupLineUp(matchId);

      final response = await api.patch<Map<String, dynamic>>(
        path: url,
        data: payload,
      );

      if (response != null && response['success'] == true) {
        Get.snackbar('Success', 'Lineup published/updated. You can continue editing.');
        await loadSavedLineup(matchId);
        matchController.fetchMatchDetails();
        // Update snapshot after successful publish
        lineupManager.updateSnapshot();
        return true;
      } else {
        throw Exception(response?['message'] ?? 'Unknown error');
      }
    } catch (e, stack) {
      debugPrint('Publish failed: $e\n$stack');
      Get.snackbar('Error', 'Failed to publish: $e');
      if (matchController != null) {
        await loadSavedLineup(matchController.matchId.value);
      }
      return false;
    } finally {
      isPublishing.value = false;
      update(); // Force GetX refresh after publish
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
    if (savedFormationCode.value.isNotEmpty) {
      return savedFormationCode.value;
    }

    final code = _displayToCode[selectedFormationType.value];
    if (code != null) return code;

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
    savedFormationCode.value = '';

    debugPrint('🔄 Formation changed manually to: $newFormation');
    _initializeLineupManager();
  }

  @override
  void onClose() {
    _pollingTimer?.cancel();
    lineupManager.dispose();
    super.onClose();
  }
}