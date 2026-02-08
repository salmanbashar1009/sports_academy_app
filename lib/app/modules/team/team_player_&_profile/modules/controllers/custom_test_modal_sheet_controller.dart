import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class CustomTestModalSheetController extends GetxController {
  // Dropdown items
  static final List<String> disciplineItems = [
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

  static final List<String> testTypeItems = [
    'Aerobic / Endurance',
    'Yo-Yo Intermittent Recovery Test Level 1',
    'Yo-Yo Intermittent Recovery Test Level 2',
    'Beep Test (Multi-Stage Shuttle Run)',
    '12-Minute Cooper Run',
    'Bronco Test',
  ];

  static final List<String> resultItems = [
    'Illinois Agility Test',
    'T-Test',
    '505 Agility Test',
    'Pro Agility (5-10-5) Test',
    'GAA Agility Grid',
  ];

  // Observable variables
  late Rx<String> selectedDiscipline;
  late Rx<String> selectedTestType;
  late Rx<String> selectedResult;

  late TextEditingController dateController;
  late TextEditingController notesController;

  @override
  void onInit() {
    super.onInit();
    selectedDiscipline = disciplineItems[0].obs;
    selectedTestType = testTypeItems[0].obs;
    selectedResult = resultItems[0].obs;

    dateController = TextEditingController();
    notesController = TextEditingController();
  }

  @override
  void onClose() {
    dateController.dispose();
    notesController.dispose();
    super.onClose();
  }

  /// Update selected discipline
  void updateDiscipline(String value) {
    selectedDiscipline.value = value;
  }

  /// Update selected test type
  void updateTestType(String value) {
    selectedTestType.value = value;
  }

  /// Update selected result
  void updateResult(String value) {
    selectedResult.value = value;
  }

  /// Validate and save test result
  bool validateInputs() {
    if (dateController.text.isEmpty) {
      Get.snackbar(
        'Validation Error',
        'Please select a date',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
    return true;
  }

  /// Save test result
  Future<void> saveTestResult() async {
    if (!validateInputs()) return;

    try {
      final testData = {
        'discipline': selectedDiscipline.value,
        'testType': selectedTestType.value,
        'result': selectedResult.value,
        'date': dateController.text,
        'notes': notesController.text,
      };

      // TODO: Implement your API call or local storage logic here
      debugPrint('Test Data Saved: $testData');

      // Show success message
      Get.snackbar(
        'Success',
        'Test result saved successfully',
        snackPosition: SnackPosition.BOTTOM,
      );

      // Close the modal
      Get.back();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to save test result: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Clear all fields
  void clearFields() {
    selectedDiscipline.value = disciplineItems[0];
    selectedTestType.value = testTypeItems[0];
    selectedResult.value = resultItems[0];
    dateController.clear();
    notesController.clear();
  }
}
