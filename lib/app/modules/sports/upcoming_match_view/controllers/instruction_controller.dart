import 'package:bikelog_strive_app/app/modules/sports/upcoming_match_view/controllers/lineout_controller.dart';
import 'package:bikelog_strive_app/app/modules/sports/upcoming_match_view/controllers/upcoming_match_view_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_services/api_exception.dart';
import '../../../../core/services/api_services/api_service.dart';
import '../../../../core/urls/urls.dart';
import '../views/models/update_match_request.dart';
import '../views/widgets/lineout/player_lineup_models.dart'; // ← import your PlayerMatchup model


// class ChecklistItem {
//   final String label;
//   bool isChecked;
//
//   ChecklistItem({
//     required this.label,
//     required this.isChecked,
//   });
// }




class InstructionsController extends GetxController {
  // ── Formation & Publish ──────────────────────────────────────────────────────
  final selectedFormationType = Rx<String?>('Select Formation');

  final publishInstructionType = Rx<String?>('KitMan');
  final publishInstructionOptions = const ['KitMan', 'Jz', 'Hoho', 'Other'];

  void publishInstructionFunction(String? newValue) {
    publishInstructionType.value = newValue;
  }

  // ── Loading States ───────────────────────────────────────────────────────────
  final isSaving = false.obs;
  final isPublishing = false.obs;

  // ── Note Controllers ─────────────────────────────────────────────────────────
  late TextEditingController generalInstructionsController;
  late TextEditingController formationNotesController;
  late TextEditingController playerMatchupNotesController;
  late TextEditingController setPiecesController;
  late TextEditingController restartsController;
  late TextEditingController remindersController;

  // ── Player Matchups ──────────────────────────────────────────────────────────
  final RxList<PlayerMatchupItem> matchupItems = <PlayerMatchupItem>[].obs;

  final RxMap<String, TextEditingController> opponentControllers =
      <String, TextEditingController>{}.obs;

  final RxMap<String, String> selectedPlayerToMatchupId = <String, String>{}.obs;

  @override
  void onInit() {
    super.onInit();

    // Initialize note controllers
    generalInstructionsController = TextEditingController();
    formationNotesController = TextEditingController();
    playerMatchupNotesController = TextEditingController();
    setPiecesController = TextEditingController();
    restartsController = TextEditingController();
    remindersController = TextEditingController();

    _addEmptyMatchup(); // Start with one matchup card
  }

  void _addEmptyMatchup() {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    matchupItems.add(PlayerMatchupItem(id: id));
    opponentControllers[id] = TextEditingController();
  }

  void addNewMatchup() {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final newItem = PlayerMatchupItem(id: id);

    matchupItems.insert(0, newItem);
    opponentControllers[id] = TextEditingController();
  }

  List<LineupPlayer> get availablePlayersForSelection {
    final lineout = Get.find<LineoutController>();
    final assigned = lineout.assignedPlayers.values
        .whereType<LineupPlayer>()
        .toList();

    final usedIds = selectedPlayerToMatchupId.keys.toSet();
    return assigned.where((p) => !usedIds.contains(p.userId)).toList();
  }

  void assignPlayerToMatchup(String matchupId, LineupPlayer player) {
    final previousEntry = selectedPlayerToMatchupId.entries.firstWhere(
          (e) => e.value == matchupId,
      orElse: () => const MapEntry<String, String>('', ''),
    );
    if (previousEntry.key.isNotEmpty) {
      selectedPlayerToMatchupId.remove(previousEntry.key);
    }

    selectedPlayerToMatchupId[player.userId] = matchupId;

    final item = matchupItems.firstWhere((m) => m.id == matchupId);
    item.selectedPlayer = player;
    matchupItems.refresh();
  }

  void removeMatchup(String id) {
    final item = matchupItems.firstWhereOrNull((m) => m.id == id);
    if (item == null) return;

    final userId = item.selectedPlayer?.userId;
    if (userId != null) {
      selectedPlayerToMatchupId.remove(userId);
    }

    matchupItems.removeWhere((m) => m.id == id);
    opponentControllers.remove(id)?.dispose();
    matchupItems.refresh();
  }

  List<PlayerMatchup> getMatchupsForApi() {
    return matchupItems
        .where((item) =>
    item.selectedPlayer != null &&
        opponentControllers[item.id]?.text.trim().isNotEmpty == true)
        .map((item) => PlayerMatchup(
      player: item.selectedPlayer!.userId,
      opponentPlayer: opponentControllers[item.id]!.text.trim(),
    ))
        .toList();
  }

  // ── MATCHDAY CHECKLIST ──────────────────────────────────────────────────────
  final checklistItems = <ChecklistItem>[
    ChecklistItem(label: 'Jerseys', isChecked: false),
    ChecklistItem(label: 'Balls', isChecked: false),
    ChecklistItem(label: 'Water', isChecked: false),
    ChecklistItem(label: 'Medical Kit', isChecked: false),
    ChecklistItem(label: 'Referee fee', isChecked: false),
  ].obs;

  void toggleChecklistItem(int index) {
    if (index >= 0 && index < checklistItems.length) {
      checklistItems[index].isChecked = !checklistItems[index].isChecked;
      checklistItems.refresh();
    }
  }

  // ── API Helpers ─────────────────────────────────────────────────────────────
  String? get matchId {
    try {
      final matchCtrl = Get.find<UpcomingMatchViewController>();
      return matchCtrl.matchId.value;
    } catch (_) {
      return null;
    }
  }

  Future<bool> saveInstructions({bool publish = false}) async {
    final currentMatchId = matchId;
    if (currentMatchId == null || currentMatchId.isEmpty) {
      Get.snackbar('Error', 'Match ID is missing');
      return false;
    }

    final api = ApiService();

    final request = UpdateMatchRequest(
      note: generalInstructionsController.text.trim().isNotEmpty
          ? generalInstructionsController.text.trim()
          : null,
      formation: Get.find<LineoutController>().getCurrentFormationCode(),
      formationNote: formationNotesController.text.trim().isNotEmpty
          ? formationNotesController.text.trim()
          : null,
      playerMatchups: getMatchupsForApi(),
      playerMatchupNote: playerMatchupNotesController.text.trim().isNotEmpty
          ? playerMatchupNotesController.text.trim()
          : null,
      setPiecesNote: setPiecesController.text.trim().isNotEmpty
          ? setPiecesController.text.trim()
          : null,
      restartNote: restartsController.text.trim().isNotEmpty
          ? restartsController.text.trim()
          : null,
      matchdayChecklist: checklistItems
          .map((item) => MatchdayChecklistItem(
        pointName: item.label,
        checked: item.isChecked,
      ))
          .toList(),
    );

    final url = Urls.updateMatchByID(currentMatchId);

    if (publish) {
      isPublishing.value = true;
    } else {
      isSaving.value = true;
    }

    try {
      final response = await api.patch(
        path: url,
        data: request.toFormData(),
      );

      if (response != null && response['success'] == true) {
        Get.snackbar(
          'Success',
          publish ? 'Instructions published successfully' : 'Instructions saved',
          backgroundColor: Colors.green[700],
          colorText: Colors.white,
        );
        return true;
      } else {
        throw Exception('Unexpected server response');
      }
    } catch (e) {
      String message = 'Failed to ${publish ? "publish" : "save"} instructions';
      if (e is ApiException) {
        message += ': ${e.message }';
      } else {
        message += ': $e';
      }
      Get.snackbar('Error', message, backgroundColor: Colors.red[700], colorText: Colors.white);
      debugPrint('❌ $message');
      return false;
    } finally {
      isSaving.value = false;
      isPublishing.value = false;
    }
  }

  @override
  void onClose() {
    generalInstructionsController.dispose();
    formationNotesController.dispose();
    playerMatchupNotesController.dispose();
    setPiecesController.dispose();
    restartsController.dispose();
    remindersController.dispose();

    for (var ctrl in opponentControllers.values) {
      ctrl.dispose();
    }
    super.onClose();
  }
}

// ── Internal Models (keep as they were) ──────────────────────────────────────
class PlayerMatchupItem {
  final String id;
  LineupPlayer? selectedPlayer;

  PlayerMatchupItem({required this.id, this.selectedPlayer});
}

class ChecklistItem {
  final String label;
  bool isChecked;

  ChecklistItem({required this.label, required this.isChecked});
}



// Internal UI state model
// class PlayerMatchupItem {
//   final String id;
//   LineupPlayer? selectedPlayer;
//
//   PlayerMatchupItem({
//     required this.id,
//     this.selectedPlayer,
//   });
// }


// class InstructionsController extends GetxController {
//   final selectedFormationType = Rx<String?>('Select Formation');
//
//   // final formationOptions = const ['Select Formation', '4-3-3', '4-3-2-1', 'Other'];
//
//   void changeFormation(String? newValue) {
//     selectedFormationType.value = newValue;
//   }
//
//   final publishInstructionType = Rx<String?>('KitMan');
//
//   final publishInstructionOptions = const ['KitMan', 'Jz', 'Hoho', 'Other'];
//
//   void publishInstructionFunction(String? newValue) {
//     publishInstructionType.value = newValue;
//   }
//
//   // static const matchupsOptions = ['jhon', 'max', 'harly', 'julian'];
//
//   final RxString selectedMatchupPlayer = ''.obs;
//   final matchups = <String, Rx<String?>>{
//     'matchups1': Rx<String?>(null),
//     'matchups2': Rx<String?>(null),
//     'matchups3': Rx<String?>(null),
//   }.obs;
//
//   late final textControllers = <String, TextEditingController>{
//     'matchups1': TextEditingController(),
//     'matchups2': TextEditingController(),
//     'matchups3': TextEditingController(),
//   };
//
//   void changeMatchup(String key, String? newValue) {
//     if (matchups.containsKey(key)) {
//       matchups[key]?.value = newValue;
//     }
//   }
//
//   String? getMatchup(String key) => matchups[key]?.value;
//
//   // ============ MATCHDAY CHECKLIST LOGIC ============
//
//   final checklistItems = <ChecklistItem>[
//     ChecklistItem(label: 'Jerseys', isChecked: false),
//     ChecklistItem(label: 'Balls', isChecked: false),
//     ChecklistItem(label: 'Water', isChecked: false),
//     ChecklistItem(label: 'Medical Kit', isChecked: false),
//     ChecklistItem(label: 'Referee fee', isChecked: false),
//   ].obs;
//
//   /// Toggle checklist item by index
//   void toggleChecklistItem(int index) {
//     if (index >= 0 && index < checklistItems.length) {
//       checklistItems[index].isChecked = !checklistItems[index].isChecked;
//       checklistItems.refresh();
//     }
//   }
//
//   /// Add new checklist item
//   void addChecklistItem(String label) {
//     checklistItems.add(ChecklistItem(label: label, isChecked: false));
//   }
//
//   /// Remove checklist item by index
//   void removeChecklistItem(int index) {
//     if (index >= 0 && index < checklistItems.length) {
//       checklistItems.removeAt(index);
//     }
//   }
//
//   /// Get count of completed items
//   int getCompletedCount() {
//     return checklistItems.where((item) => item.isChecked).length;
//   }
//
//   /// Get total count of items
//   int getTotalCount() {
//     return checklistItems.length;
//   }
//
//   /// Check if all items are completed
//   bool areAllCompleted() {
//     return checklistItems.isNotEmpty &&
//         checklistItems.every((item) => item.isChecked);
//   }
//
//   /// Reset all checklist items
//   void resetChecklist() {
//     for (var item in checklistItems) {
//       item.isChecked = false;
//     }
//     checklistItems.refresh();
//   }
//
//   @override
//   void onClose() {
//     for (var controller in textControllers.values) {
//       controller.dispose();
//     }
//     super.onClose();
//   }
// }