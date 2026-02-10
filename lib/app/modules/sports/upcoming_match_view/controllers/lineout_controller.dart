// ignore_for_file: unused_local_variable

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

  final RxList<LineupPlayer> unassignedPlayers = <LineupPlayer>[].obs;
  final RxList<LineupPlayer> availablePlayers = <LineupPlayer>[].obs;
  final RxMap<int, LineupPlayer?> assignedPlayers = <int, LineupPlayer?>{}.obs;
  final RxList<LineupPlayer?> reservePlayers = RxList<LineupPlayer?>([
    null,
    null,
    null,
  ]);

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
      debugPrint('UpcomingMatchViewController not found yet');
    }
  }

  void _validateCurrentFormation() {
    final options = formationOptions;
    if (selectedFormationType.value == 'Select Formation' || !options.contains(selectedFormationType.value)) {
      selectedFormationType.value = options.length > 1 ? options[1] : options[0];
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

      final attendingDetails = attendanceDetails.where((p) => p['isAttending'] == true).toList();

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

      _initializeLineupManager();

      if (matchId.isNotEmpty) {
        await loadSavedLineup(matchId);
      }

      int reserveIndex = lineupManager.reservePlayers.indexWhere((p) => p == null);

      for (final p in attendingDetails) {
        final userId = p['playerId']?.toString() ?? '';
        if (userId.isEmpty) continue;

        final player = availablePlayers.firstWhereOrNull((lp) => lp.userId == userId);
        if (player == null) continue;

        final alreadyAssigned = lineupManager.assignedPlayers.values.any((ap) => ap?.userId == userId) ||
            lineupManager.reservePlayers.any((rp) => rp?.userId == userId);
        if (alreadyAssigned) continue;

        final role = (p['role'] as String?)?.toLowerCase().trim() ?? '';

        if (role == 'reserve') {
          if (reserveIndex != -1 && reserveIndex < lineupManager.reservePlayers.length) {
            lineupManager.assignPlayerToReserve(reserveIndex, player);
            reserveIndex = lineupManager.reservePlayers.indexWhere((rp) => rp == null);
          }
          continue;
        }

        final posRaw = p['lineupPosition'];
        final pos = posRaw != null ? int.tryParse(posRaw.toString()) : null;
        if (pos == null || pos < 1) continue;

        if (lineupManager.assignedPlayers[pos] != null) continue;

        lineupManager.assignPlayerToPosition(pos, player);
      }

      final assignedIds = lineupManager.assignedPlayers.values.whereType<LineupPlayer>().map((p) => p.userId).toSet();
      final reserveIds = lineupManager.reservePlayers.whereType<LineupPlayer>().map((p) => p.userId).toSet();

      final unassigned = builtPlayers.where((p) => !assignedIds.contains(p.userId) && !reserveIds.contains(p.userId)).toList();

      assignedPlayers.assignAll(lineupManager.assignedPlayers);
      reservePlayers.assignAll(lineupManager.reservePlayers);
      unassignedPlayers.assignAll(unassigned);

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

      final backendFormation = data['formation'] as String? ?? savedFormationCode.value;
      if (backendFormation != savedFormationCode.value && backendFormation.isNotEmpty) {
        savedFormationCode.value = backendFormation;
        final reverseMap = _displayToCode.map((k, v) => MapEntry(v, k));
        selectedFormationType.value = reverseMap[backendFormation] ?? selectedFormationType.value;
        _validateCurrentFormation();
        _initializeLineupManager();
      }

      lineupManager.assignedPlayers.updateAll((_, __) => null);
      
      // Clear and rebuild reservePlayers to match backend if necessary
      // But for now, let's just clear what we have
      lineupManager.reservePlayers.clear();
      lineupManager.reservePlayers.addAll([null, null, null]);

      final playersList = (data['players'] as List? ?? []).cast<Map<String, dynamic>>();

      for (final entry in playersList) {
        final userId = _extractUserId(entry['playerId']);
        if (userId.isEmpty) continue;

        final player = availablePlayers.firstWhereOrNull((p) => p.userId == userId);
        if (player == null) continue;

        final role = (entry['role'] as String?)?.toLowerCase().trim() ?? 'main';
        final pos = (entry['lineupPosition'] as num?)?.toInt();

        if (role == 'reserve') {
          final freeIndex = lineupManager.reservePlayers.indexWhere((p) => p == null);
          if (freeIndex != -1) {
            lineupManager.assignPlayerToReserve(freeIndex, player);
          } else {
            // If no free index, we might need to add one
            lineupManager.reservePlayers.add(player);
          }
        } else if (pos != null && pos > 0) {
          lineupManager.assignPlayerToPosition(pos, player);
        }
      }

      assignedPlayers.assignAll(lineupManager.assignedPlayers);
      reservePlayers.assignAll(lineupManager.reservePlayers);
      unassignedPlayers.assignAll(lineupManager.unassignedPlayers);

      lineupManager.updateSnapshot();
    } catch (e) {
      debugPrint('loadSavedLineup error: $e');
    } finally {
      update();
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

    try {
      final matchController = Get.find<UpcomingMatchViewController>();
      final matchId = matchController.matchId.value;
      if (matchId.isEmpty) {
        Get.snackbar('Error', 'Match ID is missing');
        return false;
      }

      final payload = getLineupForApi();

      final api = ApiService();
      final url = Urls.setupLineUp(matchId);

      final response = await api.patch<Map<String, dynamic>>(path: url, data: payload);

      if (response != null && response['success'] == true) {
        Get.snackbar('Success', 'Lineup published/updated.');
        lineupManager.updateSnapshot();

        assignedPlayers.assignAll(lineupManager.assignedPlayers);
        reservePlayers.assignAll(lineupManager.reservePlayers);
        unassignedPlayers.assignAll(lineupManager.unassignedPlayers);

        await loadSavedLineup(matchId);
        await matchController.fetchMatchDetails();
        return true;
      } else {
        throw Exception(response?['message'] ?? 'Unknown error');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to publish: $e');
      return false;
    } finally {
      isPublishing.value = false;
      update();
    }
  }

  Future<void> clearLineup() async {
    if (!isEditable.value || isPublishing.value) return;

    try {
      final matchController = Get.find<UpcomingMatchViewController>();
      final matchId = matchController.matchId.value;
      if (matchId.isEmpty) return;

      isPublishing.value = true;
      final api = ApiService();
      final url = Urls.clearLineUp(matchId);

      // Using DELETE method as it's common for clearing/deleting resources
      final response = await api.delete<Map<String, dynamic>>(path: url);

      if (response != null && response['success'] == true) {
        lineupManager.clearLineup();

        // Sync the controller's observable lists with the manager's updated state
        assignedPlayers.assignAll(lineupManager.assignedPlayers);
        reservePlayers.assignAll(lineupManager.reservePlayers);
        unassignedPlayers.assignAll(lineupManager.unassignedPlayers);

        Get.snackbar('Success', response['message'] ?? 'Successfully Cleared Line-Up');

        // Refresh match details to stay in sync
        await matchController.fetchMatchDetails();
      } else {
        Get.snackbar('Error', response?['message'] ?? 'Failed to clear lineup');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to clear lineup: $e');
      debugPrint('clearLineup error: $e');
    } finally {
      isPublishing.value = false;
      update();
    }
  }

  Map<String, dynamic> getLineupForApi() {
    final List<Map<String, dynamic>> lineUp = [];
    assignedPlayers.forEach((position, player) {
      if (player != null && position > 0) {
        lineUp.add({'userId': player.userId, 'position': position});
      }
    });

    final reservePlayersList = reservePlayers.whereType<LineupPlayer>().map((p) => p.userId).toList();

    return {
      'lineUp': lineUp,
      'reservePlayers': reservePlayersList,
    };
  }

  String getCurrentFormationCode() {
    if (savedFormationCode.value.isNotEmpty) return savedFormationCode.value;
    return _displayToCode[selectedFormationType.value] ??
        (selectedSport.value == 'rugby'
            ? 'FORMATION_RUGBY_STANDARD'
            : selectedSport.value == 'gaa_football'
            ? 'FORMATION_GAA_33233'
            : selectedSport.value == 'austraillian_football'
            ? 'FORMATION_AFL'
            : 'FORMATION_433');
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

  ({bool isField, int? pos, int? reserveIndex})? findPlayerLocation(LineupPlayer player) {
    for (final entry in assignedPlayers.entries) {
      if (entry.value?.userId == player.userId) {
        return (isField: true, pos: entry.key, reserveIndex: null);
      }
    }
    for (int i = 0; i < reservePlayers.length; i++) {
      if (reservePlayers[i]?.userId == player.userId) {
        return (isField: false, pos: null, reserveIndex: i);
      }
    }
    return null;
  }

  void swapPlayers(LineupPlayer sourcePlayer, LineupPlayer targetPlayer) {
    final sourceLoc = findPlayerLocation(sourcePlayer);
    final targetLoc = findPlayerLocation(targetPlayer);
    if (sourceLoc == null || targetLoc == null) return;

    lineupManager.removePlayer(sourcePlayer);
    lineupManager.removePlayer(targetPlayer);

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

  void movePlayerToPosition(
      LineupPlayer player,
      int targetPos, {
        bool isReserve = false,
        int? reserveIndex,
      }) {
    final currentLoc = findPlayerLocation(player);

    if (currentLoc != null) {
      lineupManager.removePlayer(player);
    }

    if (isReserve && reserveIndex != null) {
      lineupManager.assignPlayerToReserve(reserveIndex, player);
    } else {
      lineupManager.assignPlayerToPosition(targetPos, player);
    }
  }

  void addReserveSlot() {
    lineupManager.addReserveSlot();
  }

  void resetPlayer(LineupPlayer player) {
    final currentLoc = findPlayerLocation(player);
    if (currentLoc == null) return;

    lineupManager.removePlayer(player);
  }

  @override
  void onClose() {
    _pollingTimer?.cancel();
    lineupManager.dispose();
    super.onClose();
  }
}
