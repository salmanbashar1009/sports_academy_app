import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class AddResultController extends GetxController {
  // Observable variables
  final Rx<String> selectedDiscipline = 'Speed'.obs;
  final Rx<String> selectedTestType = 'Aerobic / Endurance'.obs;
  final Rx<String> selectedResult = 'Illinois Agility Test'.obs;

  // Text controllers
  late TextEditingController dateController;
  late TextEditingController notesController;

  // Dropdown items
  final List<String> disciplineItems = [
    'Speed',
    'Agility',
    'Power',
    'Strength',
    'Anaerobic / Repeat Sprint',
    'Flexibility / Mobility',
    'Body Composition',
    'Monitoring',
    'Aerobic / Endurance',
  ];

  final List<String> testTypeItems = [
    'Aerobic / Endurance',
    'Yo-Yo Intermittent Recovery Test Level 1',
    'Yo-Yo Intermittent Recovery Test Level 2',
    'Beep Test (Multi-Stage Shuttle Run)',
    '12-Minute Cooper Run',
    'Bronco Test',
  ];

  final List<String> resultItems = [
    'Illinois Agility Test',
    'T-Test',
    '505 Agility Test',
    'Pro Agility (5-10-5) Test',
    'GAA Agility Grid',
  ];

  @override
  void onInit() {
    super.onInit();
    _initializeControllers();
  }

  void _initializeControllers() {
    dateController = TextEditingController();
    notesController = TextEditingController();
  }

  // Update discipline
  void updateDiscipline(String? value) {
    if (value != null) {
      selectedDiscipline.value = value;
    }
  }

  // Update test type
  void updateTestType(String? value) {
    if (value != null) {
      selectedTestType.value = value;
    }
  }

  // Update result
  void updateResult(String? value) {
    if (value != null) {
      selectedResult.value = value;
    }
  }

  // Validate form
  bool validateForm() {
    if (dateController.text.isEmpty) {
      Get.snackbar('Error', 'Please select a date');
      return false;
    }
    if (notesController.text.isEmpty) {
      Get.snackbar('Error', 'Please enter notes');
      return false;
    }
    return true;
  }

  // Save result
  Future<void> saveResult() async {
    if (!validateForm()) return;

    try {
      // Create result data object
      final resultData = {
        'discipline': selectedDiscipline.value,
        'testType': selectedTestType.value,
        'result': selectedResult.value,
        'date': dateController.text,
        'notes': notesController.text,
      };

      // TODO: Send data to API or database
      debugPrint('Result Data: $resultData');

      Get.snackbar('Success', 'Result saved successfully');
      Get.back();
    } catch (e) {
      Get.snackbar('Error', 'Failed to save result: $e');
    }
  }

  // Clear form
  void clearForm() {
    selectedDiscipline.value = disciplineItems[0];
    selectedTestType.value = testTypeItems[0];
    selectedResult.value = resultItems[0];
    dateController.clear();
    notesController.clear();
  }

  @override
  void onClose() {
    dateController.dispose();
    notesController.dispose();
    super.onClose();
  }
}
