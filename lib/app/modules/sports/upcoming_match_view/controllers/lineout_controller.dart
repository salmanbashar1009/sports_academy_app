// lib/app/modules/sports/upcoming_match_view/controllers/lineout_controller.dart
import 'dart:async';
import 'dart:convert';
import 'package:bikelog_strive_app/app/modules/sports/upcoming_match_view/controllers/upcoming_match_view_controller.dart';
import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:collection/collection.dart';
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
        return const ['Select Formation', 'rugby'];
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

  final RxList<LineupPlayer> unassignedPlayers = <LineupPlayer>[].obs;
  final RxList<LineupPlayer> availablePlayers = <LineupPlayer>[].obs;
  final RxMap<int, LineupPlayer?> assignedPlayers = <int, LineupPlayer?>{}.obs;
  final RxList<LineupPlayer?> reservePlayers = RxList<LineupPlayer?>([null, null, null]);

  late LineupManager lineupManager;

  final isEditable = false.obs;
  final isLoading = true.obs;
  final isPublishing = false.obs;

  final storage = const FlutterSecureStorage();

  Timer? _pollingTimer;

  @override
  void onInit() {
    super.onInit();

    try {
      final matchController = Get.find<UpcomingMatchViewController>();
      ever(matchController.sport, (String sportValue) {
        final newSport = sportToPitchKey[sportValue.toLowerCase().trim()] ?? 'soccer';
        if (selectedSport.value != newSport) {
          selectedSport.value = newSport;
          _validateCurrentFormation();
        }
      });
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

      debugPrint('🏟️ Initializing lineup for sport: $sport → ${selectedSport.value}');

      // 1. Initialize manager with current formation
      _initializeLineupManager();

      // 2. Load backend lineup first (most authoritative)
      if (matchId.isNotEmpty) {
        await loadSavedLineup(matchId);
      }

      // 3. Apply attendance-based fallback assignments
      //    (only fill empty slots/reserves — backend has priority)
      final attending = attendanceDetails.where((p) => p['isAttending'] == true).toList();

      int autoNumber = 1;
      final List<LineupPlayer> fallbackUnassigned = [];

      for (final p in attending) {
        final userId = p['playerId']?.toString() ?? 'unknown_$autoNumber';
        final name = '${p['firstName'] ?? ''} ${p['lastName'] ?? ''}'.trim();
        final role = (p['role'] ?? '').toString().toLowerCase();
        final posRaw = p['lineupPosition'];

        final player = LineupPlayer(
          userId: userId,
          name: name.isNotEmpty ? name : 'Unknown Player',
          number: autoNumber++,
          imageUrl: 'https://i.pravatar.cc/140?img=${userId.hashCode % 64}',
        );

        // ── Main players with position ───────────────────────────────
        if (role == 'main' && posRaw != null) {
          final pos = int.tryParse(posRaw.toString());
          if (pos != null && pos >= 1 && lineupManager.assignedPlayers.containsKey(pos)) {
            if (lineupManager.assignedPlayers[pos] == null) {
              lineupManager.assignPlayerToPosition(pos, player);
              debugPrint("Attendance fallback → Main: ${player.name} → pos $pos");
            }
            continue;
          }
        }

        // ── Reserve role players ─────────────────────────────────────
        if (role == 'reserve') {
          for (int i = 0; i < lineupManager.reservePlayers.length; i++) {
            if (lineupManager.reservePlayers[i] == null) {
              lineupManager.assignPlayerToReserve(i, player);
              debugPrint("Attendance fallback → Reserve: ${player.name} → bench $i");
              break;
            }
          }
          continue;
        }

        // ── Others → unassigned ──────────────────────────────────────
        fallbackUnassigned.add(player);
      }

      // 4. Add remaining players to unassigned (not assigned by backend or attendance)
      final assignedIds = {
        ...lineupManager.assignedPlayers.values.whereType<LineupPlayer>().map((p) => p.userId),
        ...lineupManager.reservePlayers.whereType<LineupPlayer>().map((p) => p.userId),
      };

      final remaining = fallbackUnassigned.where((p) => !assignedIds.contains(p.userId)).toList();
      availablePlayers.addAll(remaining);

      debugPrint("Final available/unassigned: ${availablePlayers.length}");
      debugPrint("Assigned on field: ${lineupManager.assignedPlayers.values.whereType<LineupPlayer>().length}");
      debugPrint("Reserves filled: ${lineupManager.reservePlayers.whereType<LineupPlayer>().length}");

      // 5. Sync observables
      assignedPlayers.assignAll(lineupManager.assignedPlayers);
      reservePlayers.assignAll(lineupManager.reservePlayers);
      unassignedPlayers.assignAll(lineupManager.unassignedPlayers);

      // 6. Permissions & polling
      final role = await storage.read(key: 'role');
      isEditable.value = role?.toLowerCase() == 'admin' || role?.toLowerCase() == 'coach';

      if (matchId.isNotEmpty && !isEditable.value) {
        _startPolling(matchId);
      }
    } catch (e, st) {
      debugPrint('initializeFromMatchData failed: $e\n$st');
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

      // Formation handling
      final backendFormation = data['formation'] as String? ?? savedFormationCode.value;
      final bool formationChanged = backendFormation.isNotEmpty && backendFormation != savedFormationCode.value;

      if (formationChanged) {
        debugPrint("Formation changed to: $backendFormation");
        savedFormationCode.value = backendFormation;
        final reverseMap = _displayToCode.map((k, v) => MapEntry(v, k));
        selectedFormationType.value = reverseMap[backendFormation] ?? selectedFormationType.value;
        _validateCurrentFormation();
        _initializeLineupManager();
      }

      // Load main lineup
      final lineupList = (data['lineUp'] as List? ?? data['playerMatchup'] as List? ?? []).cast<Map<String, dynamic>>();

      int assignedCount = 0;
      for (final entry in lineupList) {
        final pos = (entry['position'] as num?)?.toInt();
        if (pos == null || pos < 1) continue;

        final userId = _extractUserId(entry['userId']);
        if (userId.isEmpty) continue;

        final player = availablePlayers.firstWhereOrNull((p) => p.userId == userId);
        if (player != null && lineupManager.assignedPlayers.containsKey(pos)) {
          lineupManager.assignPlayerToPosition(pos, player);
          assignedCount++;
        }
      }

      // Load reserves
      final reservesList = (data['reservePlayers'] as List? ?? []).cast<dynamic>();
      int reserveCount = 0;
      for (int i = 0; i < reservesList.length && i < reservePlayers.length; i++) {
        final userId = _extractUserId(reservesList[i]);
        if (userId.isEmpty) continue;

        final player = availablePlayers.firstWhereOrNull((p) => p.userId == userId);
        if (player != null) {
          lineupManager.assignPlayerToReserve(i, player);
          reserveCount++;
        }
      }

      assignedPlayers.assignAll(lineupManager.assignedPlayers);
      reservePlayers.assignAll(lineupManager.reservePlayers);
      unassignedPlayers.assignAll(lineupManager.unassignedPlayers);

      debugPrint("Backend loaded → Field: $assignedCount | Reserves: $reserveCount");
    } catch (e, st) {
      debugPrint('loadSavedLineup failed: $e\n$st');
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

      debugPrint('Publishing lineup: ${jsonEncode(payload)}');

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
        throw Exception(response?['message'] ?? 'Unknown error');
      }
    } catch (e, stack) {
      debugPrint('Publish failed: $e\n$stack');
      Get.snackbar('Error', 'Failed to publish lineup: $e');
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
    if (savedFormationCode.value.isNotEmpty) return savedFormationCode.value;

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
    _initializeLineupManager();
  }

  @override
  void onClose() {
    _pollingTimer?.cancel();
    lineupManager.dispose();
    super.onClose();
  }
}