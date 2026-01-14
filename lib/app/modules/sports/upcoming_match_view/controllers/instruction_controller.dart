import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChecklistItem {
  final String label;
  bool isChecked;

  ChecklistItem({
    required this.label,
    required this.isChecked,
  });
}

class InstructionsController extends GetxController {
  final selectedFormationType = Rx<String?>('Select Formation');

  // final formationOptions = const ['Select Formation', '4-3-3', '4-3-2-1', 'Other'];

  void changeFormation(String? newValue) {
    selectedFormationType.value = newValue;
  }

  final publishInstructionType = Rx<String?>('KitMan');

  final publishInstructionOptions = const ['KitMan', 'Jz', 'Hoho', 'Other'];

  void publishInstructionFunction(String? newValue) {
    publishInstructionType.value = newValue;
  }

  // static const matchupsOptions = ['jhon', 'max', 'harly', 'julian'];

  final RxString selectedMatchupPlayer = ''.obs;
  final matchups = <String, Rx<String?>>{
    'matchups1': Rx<String?>(null),
    'matchups2': Rx<String?>(null),
    'matchups3': Rx<String?>(null),
  }.obs;

  late final textControllers = <String, TextEditingController>{
    'matchups1': TextEditingController(),
    'matchups2': TextEditingController(),
    'matchups3': TextEditingController(),
  };

  void changeMatchup(String key, String? newValue) {
    if (matchups.containsKey(key)) {
      matchups[key]?.value = newValue;
    }
  }

  String? getMatchup(String key) => matchups[key]?.value;

  // ============ MATCHDAY CHECKLIST LOGIC ============

  final checklistItems = <ChecklistItem>[
    ChecklistItem(label: 'Jerseys', isChecked: false),
    ChecklistItem(label: 'Balls', isChecked: false),
    ChecklistItem(label: 'Water', isChecked: false),
    ChecklistItem(label: 'Medical Kit', isChecked: false),
    ChecklistItem(label: 'Referee fee', isChecked: false),
  ].obs;

  /// Toggle checklist item by index
  void toggleChecklistItem(int index) {
    if (index >= 0 && index < checklistItems.length) {
      checklistItems[index].isChecked = !checklistItems[index].isChecked;
      checklistItems.refresh();
    }
  }

  /// Add new checklist item
  void addChecklistItem(String label) {
    checklistItems.add(ChecklistItem(label: label, isChecked: false));
  }

  /// Remove checklist item by index
  void removeChecklistItem(int index) {
    if (index >= 0 && index < checklistItems.length) {
      checklistItems.removeAt(index);
    }
  }

  /// Get count of completed items
  int getCompletedCount() {
    return checklistItems.where((item) => item.isChecked).length;
  }

  /// Get total count of items
  int getTotalCount() {
    return checklistItems.length;
  }

  /// Check if all items are completed
  bool areAllCompleted() {
    return checklistItems.isNotEmpty &&
        checklistItems.every((item) => item.isChecked);
  }

  /// Reset all checklist items
  void resetChecklist() {
    for (var item in checklistItems) {
      item.isChecked = false;
    }
    checklistItems.refresh();
  }

  @override
  void onClose() {
    for (var controller in textControllers.values) {
      controller.dispose();
    }
    super.onClose();
  }
}