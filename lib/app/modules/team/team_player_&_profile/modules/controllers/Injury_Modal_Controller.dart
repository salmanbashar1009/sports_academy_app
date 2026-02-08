import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class InjuryController extends GetxController {
  // Text Controllers
  final TextEditingController notesController = TextEditingController();

  // Observables
  final selectedDiscipline = Rxn<String>();
  final selectedTestType = Rxn<String>();
  final selectedResult = Rxn<String>();
  final injuryDate = Rxn<String>();
  final returnToTrainingDate = Rxn<String>();
  final notes = Rxn<String>();
  final isLoading = false.obs;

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
    notesController.addListener(() {
      notes.value = notesController.text;
    });

    // Initialize with default values
    selectedDiscipline.value = disciplineItems[0];
    selectedTestType.value = testTypeItems[0];
    selectedResult.value = resultItems[0];
  }

  void updateDiscipline(String? value) {
    if (value != null) selectedDiscipline.value = value;
  }

  void updateTestType(String? value) {
    if (value != null) selectedTestType.value = value;
  }

  void updateResult(String? value) {
    if (value != null) selectedResult.value = value;
  }

  void updateInjuryDate(String value) {
    injuryDate.value = value;
  }

  void updateReturnToTrainingDate(String value) {
    returnToTrainingDate.value = value;
  }

  Future<void> saveInjury() async {
    try {
      isLoading.value = true;

      if (selectedDiscipline.value == null ||
          injuryDate.value == null ||
          returnToTrainingDate.value == null) {
        Get.snackbar(
          'Validation Error',
          'Please fill all required fields',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      debugPrint('Saving Injury:');
      debugPrint('Discipline: ${selectedDiscipline.value}');
      debugPrint('Injury Date: ${injuryDate.value}');
      debugPrint('Return to Training: ${returnToTrainingDate.value}');
      debugPrint('Notes: ${notes.value}');

      Get.snackbar(
        'Success',
        'Injury record saved successfully',
        snackPosition: SnackPosition.BOTTOM,
      );

      Get.back();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to save injury: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void resetForm() {
    selectedDiscipline.value = disciplineItems[0];
    selectedTestType.value = testTypeItems[0];
    selectedResult.value = resultItems[0];
    injuryDate.value = null;
    returnToTrainingDate.value = null;
    notes.value = null;
    notesController.clear();
  }
}
