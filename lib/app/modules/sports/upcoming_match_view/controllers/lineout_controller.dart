import 'dart:async';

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
        return const ['Select Formation', '4-3-3', '4-4-2', '3-5-2', '4-2-3-1'];
      case 'rugby':
        return const ['Select Formation', 'rugby'];
      case 'gaa_football':
        return const ['Select Formation', '3-3-2-3-3', '4-2-2-3-3'];
      case 'austraillian_football':
        return const ['Select Formation', 'AFL', '3-4-2-3-2'];
      default:
        return const ['Select Formation', '4-3-3', '4-4-2', '3-5-2', '4-2-3-1'];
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
  final RxList<LineupPlayer?> reservePlayers = RxList<LineupPlayer?>([
    null,
    null,
    null,
  ]);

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
        final newSport =
            sportToPitchKey[sportValue.toLowerCase().trim()] ?? 'soccer';
        if (selectedSport.value != newSport) {
          selectedSport.value = newSport;
          _validateCurrentFormation();
        }
        debugPrint(
          '🎯 LineoutController: Sport updated to ${selectedSport.value} from ${sportValue}',
        );
      });
      // Initial value
      if (matchController.sport.value.isNotEmpty) {
        selectedSport.value =
            sportToPitchKey[matchController.sport.value.toLowerCase().trim()] ??
                'soccer';
        _validateCurrentFormation();
      }
    } catch (e) {
      debugPrint(
        'LineoutController: UpcomingMatchViewController not found yet',
      );
    }
  }

  void _validateCurrentFormation() {
    final options = formationOptions;

    if (selectedFormationType.value == 'Select Formation' ||
        !options.contains(selectedFormationType.value)) {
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

      // ── STEP 1: Build availablePlayers from attendanceDetails FIRST ──────
      final attendingDetails = attendanceDetails
          .where((p) => p['isAttending'] == true)
          .toList();

      int numberCounter = 1;
      final List<LineupPlayer> builtPlayers = [];

      for (final p in attendingDetails) {
        final userId = p['playerId']?.toString() ?? 'unknown_$numberCounter';
        final name = '${p['firstName'] ?? ''} ${p['lastName'] ?? ''}'.trim();

        final player = LineupPlayer(
          userId: userId,
          name: name.isNotEmpty ? name : 'Unknown Player',
          number: numberCounter++,
          imageUrl: 'https://i.pravatar.cc/140?img=${userId.hashCode % 64}',
        );

        builtPlayers.add(player);
      }

      availablePlayers.assignAll(builtPlayers);
      debugPrint('Built availablePlayers: ${availablePlayers.length}');

      // ── STEP 2: Create empty lineup manager ────────────────────────────
      _initializeLineupManager();

      // ── STEP 3: Load backend lineup (authoritative source) ─────────────
      if (matchId.isNotEmpty) {
        await loadSavedLineup(matchId);
      }

      // ── STEP 4: Fallback assignments from attendanceDetails ────────────
      // Only fill positions that are STILL EMPTY after the backend load.
      int reserveIndex = lineupManager.reservePlayers.indexWhere(
            (p) => p == null,
      );

      for (final p in attendingDetails) {
        final userId = p['playerId']?.toString() ?? '';
        if (userId.isEmpty) continue;

        final player = availablePlayers.cast<LineupPlayer?>().firstWhere(
              (lp) => lp?.userId == userId,
          orElse: () => null,
        );
        if (player == null) continue;

        // Skip if already assigned to a field position or reserve by backend
        final alreadyOnField = lineupManager.assignedPlayers.values.any(
              (ap) => ap?.userId == userId,
        );
        final alreadyInReserve = lineupManager.reservePlayers.any(
              (rp) => rp?.userId == userId,
        );
        if (alreadyOnField || alreadyInReserve) continue;

        final role = (p['role'] as String?)?.toLowerCase().trim() ?? '';

        if (role == 'reserve') {
          if (reserveIndex != -1 &&
              reserveIndex < lineupManager.reservePlayers.length) {
            lineupManager.assignPlayerToReserve(reserveIndex, player);
            debugPrint('Fallback to reserve: ${player.name}');
            reserveIndex = lineupManager.reservePlayers.indexWhere(
                  (rp) => rp == null,
            );
          }
          continue;
        }

        final lineupPosRaw = p['lineupPosition'];
        if (lineupPosRaw == null) continue;

        final pos = int.tryParse(lineupPosRaw.toString());
        if (pos == null || pos < 1) continue;

        // Skip if position already occupied by backend
        if (lineupManager.assignedPlayers[pos] != null) {
          debugPrint(
            "Position $pos already set by backend → skipping attendance fallback",
          );
          continue;
        }

        lineupManager.assignPlayerToPosition(pos, player);
        debugPrint(
          "Fallback assign from attendance: ${player.name} → position $pos",
        );
      }

      // ── STEP 5: Compute final unassigned list ──────────────────────────
      final assignedUserIds = lineupManager.assignedPlayers.values
          .whereType<LineupPlayer>()
          .map((p) => p.userId)
          .toSet();

      final reserveUserIds = lineupManager.reservePlayers
          .whereType<LineupPlayer>()
          .map((p) => p.userId)
          .toSet();

      final unassigned = builtPlayers
          .where(
            (p) =>
        !assignedUserIds.contains(p.userId) &&
            !reserveUserIds.contains(p.userId),
      )
          .toList();

      debugPrint("Final unassigned count: ${unassigned.length}");

      // ── STEP 6: Force UI sync ───────────────────────────────────────────
      assignedPlayers.assignAll(lineupManager.assignedPlayers);
      reservePlayers.assignAll(lineupManager.reservePlayers);
      unassignedPlayers.assignAll(unassigned);

      // Role & polling
      final role = await storage.read(key: 'role');
      isEditable.value =
          role?.toLowerCase() == 'admin' || role?.toLowerCase() == 'coach';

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
      assignedPlayers: {
        for (int i = 1; i <= formation.playerCount; i++) i: null,
      },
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
      final response = await api.get<Map<String, dynamic>>(
        path: '/matchSession/$matchId',
      );
      if (response == null || response['success'] != true) return;

      final data = response['data'] as Map<String, dynamic>? ?? {};

      // Formation handling
      final backendFormation =
          data['formation'] as String? ?? savedFormationCode.value;
      if (backendFormation != savedFormationCode.value &&
          backendFormation.isNotEmpty) {
        savedFormationCode.value = backendFormation;
        final reverseMap = _displayToCode.map((k, v) => MapEntry(v, k));
        selectedFormationType.value =
            reverseMap[backendFormation] ?? selectedFormationType.value;
        _validateCurrentFormation();
        _initializeLineupManager();
      }

      // Clear local state before repopulating
      lineupManager.assignedPlayers.updateAll((_, __) => null);
      lineupManager.reservePlayers.fillRange(
        0,
        lineupManager.reservePlayers.length,
        null,
      );

      // Load from "players" array (backend format)
      final playersList = (data['players'] as List? ?? [])
          .cast<Map<String, dynamic>>();

      int assignedCount = 0;
      int reserveCount = 0;

      for (final entry in playersList) {
        // ── FIX: playerId can arrive as a nested object { _id: "..." }
        //         OR as a plain string "..." depending on whether the
        //         response is populated or echoed from the PATCH.
        //         _extractUserId handles both cases.
        final userId = _extractUserId(entry['playerId']);
        if (userId.isEmpty) {
          debugPrint(
            '⚠️ loadSavedLineup: skipping entry with empty userId. Raw playerId = ${entry['playerId']}',
          );
          continue;
        }

        final player = availablePlayers.cast<LineupPlayer?>().firstWhere(
              (p) => p?.userId == userId,
          orElse: () => null,
        );
        if (player == null) {
          debugPrint(
            '⚠️ loadSavedLineup: no match in availablePlayers for userId=$userId',
          );
          continue;
        }

        final role = (entry['role'] as String?)?.toLowerCase().trim() ?? 'main';
        final pos = (entry['lineupPosition'] as num?)?.toInt();

        if (role == 'reserve') {
          final freeIndex = lineupManager.reservePlayers.indexWhere(
                (p) => p == null,
          );
          if (freeIndex != -1) {
            lineupManager.assignPlayerToReserve(freeIndex, player);
            reserveCount++;
          }
        } else if (pos != null && pos > 0) {
          lineupManager.assignPlayerToPosition(pos, player);
          assignedCount++;
        }
      }

      // Sync Rx observables so Obx widgets rebuild
      assignedPlayers.assignAll(lineupManager.assignedPlayers);
      reservePlayers.assignAll(lineupManager.reservePlayers);
      unassignedPlayers.assignAll(lineupManager.unassignedPlayers);

      lineupManager.updateSnapshot();

      debugPrint("Loaded → Field: $assignedCount, Reserves: $reserveCount");
    } catch (e) {
      debugPrint('loadSavedLineup error: $e');
    } finally {
      update();
    }
  }

  /// Extracts a userId string regardless of whether the raw value is:
  ///   • a plain String          "65abc123..."
  ///   • a populated Map         { "_id": "65abc123...", "name": ... }
  ///   • null
  String _extractUserId(dynamic value) {
    if (value == null) return '';
    if (value is String) return value.trim();
    if (value is Map) {
      return (value['_id'] ?? value['id'] ?? value['userId'] ?? '')
          .toString()
          .trim();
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

      final payload = getLineupForApi();

      debugPrint('Publishing payload:');
      debugPrint(payload.toString());

      final api = ApiService();
      final url = Urls.setupLineUp(matchId);

      final response = await api.patch<Map<String, dynamic>>(
        path: url,
        data: payload,
      );

      if (response != null && response['success'] == true) {
        Get.snackbar('Success', 'Lineup published/updated.');

        // ── Step A: Lock the current local state as the new snapshot.
        //    The local state is exactly what we just sent and the server
        //    accepted — it IS authoritative right now.
        lineupManager.updateSnapshot();

        // ── Step B: Force Rx sync so the UI reflects the snapshot
        //    immediately without waiting for a GET round-trip.
        assignedPlayers.assignAll(lineupManager.assignedPlayers);
        reservePlayers.assignAll(lineupManager.reservePlayers);
        unassignedPlayers.assignAll(lineupManager.unassignedPlayers);

        // ── Step C: Now do the authoritative GET reload.
        //    This will overwrite with whatever the server actually stored.
        //    If the server echoes back the same thing (normal case) the UI
        //    won't flicker because the data is identical.
        await loadSavedLineup(matchId);

        // ── Step D: Refresh the parent match details (attendance counts etc.)
        //    This must come AFTER loadSavedLineup so it cannot race and
        //    trigger a stale initializeFromMatchData that stomps the lineup.
        await matchController.fetchMatchDetails(); // Updated to await for safety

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
      update();
    }
  }

  Map<String, dynamic> getLineupForApi() {
    // Build lineUp array: only players on the field
    final List<Map<String, dynamic>> lineUp = [];

    assignedPlayers.forEach((position, player) {
      if (player != null && position > 0) {
        lineUp.add({
          'userId': player.userId,
          'position': position,
        });
      }
    });

    // Build reservePlayers array: only userIds of reserves
    final List<String> reservePlayersList = reservePlayers
        .whereType<LineupPlayer>()
        .map((p) => p.userId)
        .toList();

    // Final payload — this is what your backend expects!
    final payload = {
      'lineUp': lineUp,
      'reservePlayers': reservePlayersList,
      // 'formation': getCurrentFormationCode(),
    };

    debugPrint('Correct payload → $payload');
    return payload;
  }

  String getCurrentFormationCode() {
    if (savedFormationCode.value.isNotEmpty) {
      return savedFormationCode.value;
    }

    final code = _displayToCode[selectedFormationType.value];
    if (code != null) return code;

    switch (selectedSport.value) {
      case 'rugby':
        return 'FORMATION_RUGBY_STANDARD';
      case 'gaa_football':
        return 'FORMATION_GAA_33233';
      case 'austraillian_football':
        return 'FORMATION_AFL';
      default:
        return 'FORMATION_433';
    }
  }

  String getPitchImagePath() {
    return 'assets/game_pitch/${selectedSport.value}.png';
  }

  void changeFormation(String newFormation) {
    if (newFormation == 'Select Formation' ||
        newFormation == selectedFormationType.value)
      return;

    selectedFormationType.value = newFormation;
    savedFormationCode.value = '';

    debugPrint('🔄 Formation changed manually to: $newFormation');
    _initializeLineupManager();
  }

  // ── NEW: Helper to find current location of a player ─────────────────────
  // Returns a record with the position type and index.
  // Used in the view's onAccept to remove from old spot before assigning new.
  ({bool isField, int? pos, int? reserveIndex})? findPlayerLocation(
      LineupPlayer player) {
    // Check field positions
    for (final entry in assignedPlayers.entries) {
      if (entry.value?.userId == player.userId) {
        return (isField: true, pos: entry.key, reserveIndex: null);
      }
    }

    // Check reserves
    for (int i = 0; i < reservePlayers.length; i++) {
      if (reservePlayers[i]?.userId == player.userId) {
        return (isField: false, pos: null, reserveIndex: i);
      }
    }

    // In unassigned / available
    return null;
  }

  // ── NEW: Method to swap two players between positions ────────────────────
  // Can be called from view when dropping on an occupied slot.
  // Handles field-field, field-reserve, reserve-reserve.
  void swapPlayers(
      LineupPlayer sourcePlayer,
      LineupPlayer targetPlayer,
      ) {
    final sourceLoc = findPlayerLocation(sourcePlayer);
    final targetLoc = findPlayerLocation(targetPlayer);

    if (sourceLoc == null || targetLoc == null) return;

    // Temporarily remove both
    if (sourceLoc.isField) {
      lineupManager.removePlayerFromPosition(sourceLoc.pos!);
    } else {
      lineupManager.removePlayerFromReserve(sourceLoc.reserveIndex!);
    }

    if (targetLoc.isField) {
      lineupManager.removePlayerFromPosition(targetLoc.pos!);
    } else {
      lineupManager.removePlayerFromReserve(targetLoc.reserveIndex!);
    }

    // Re-assign swapped
    if (sourceLoc.isField) {
      lineupManager.assignPlayerToPosition(sourceLoc.pos!, targetPlayer);
    } else {
      lineupManager.assignPlayerToReserve(sourceLoc.reserveIndex!, targetPlayer);
    }

    if (targetLoc.isField) {
      lineupManager.assignPlayerToPosition(targetLoc.pos!, sourcePlayer);
    } else {
      lineupManager.assignPlayerToReserve(targetLoc.reserveIndex!, sourcePlayer);
    }
  }

  // ── NEW: Method to move a player to a new empty position ─────────────────
  // Handles removing from old location (field/reserve/unassigned) and assigning to new.
  // Call from view's onAccept if target is empty.
  void movePlayerToPosition(
      LineupPlayer player,
      int targetPos, {
        bool isReserve = false,
        int? reserveIndex,
      }) {
    final currentLoc = findPlayerLocation(player);

    // Remove from current location
    if (currentLoc != null) {
      if (currentLoc.isField) {
        lineupManager.removePlayerFromPosition(currentLoc.pos!);
      } else {
        lineupManager.removePlayerFromReserve(currentLoc.reserveIndex!);
      }
    } else {
      // From unassigned
      unassignedPlayers.removeWhere((p) => p.userId == player.userId);
      availablePlayers.removeWhere((p) => p.userId == player.userId);
    }

    // Assign to new
    if (isReserve) {
      lineupManager.assignPlayerToReserve(reserveIndex!, player);
    } else {
      lineupManager.assignPlayerToPosition(targetPos, player);
    }
  }

  // ── NEW: Method to reset / remove a player back to unassigned ────────────
  // Call from view on long-press or drag-to-trash, etc.
  void resetPlayer(LineupPlayer player) {
    final currentLoc = findPlayerLocation(player);
    if (currentLoc == null) return;

    if (currentLoc.isField) {
      lineupManager.removePlayerFromPosition(currentLoc.pos!);
    } else {
      lineupManager.removePlayerFromReserve(currentLoc.reserveIndex!);
    }

    // Add back to unassigned
    unassignedPlayers.add(player);
  }

  @override
  void onClose() {
    _pollingTimer?.cancel();
    lineupManager.dispose();
    super.onClose();
  }
}