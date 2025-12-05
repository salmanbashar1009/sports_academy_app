// upcoming_match_controller.dart - Updated controller with formation support
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LineoutController extends GetxController {
  // Formation related
  final formationOptions = const [
    'Select Formation',
    '4-3-3',
    '4-2-3-1',
    '3-5-2',
    '4-4-2',
  ];
  final selectedFormationType = RxString('Select Formation');

  /// Change formation
  void changeFormation(String? formation) {
    if (formation != null && formation != 'Select Formation') {
      selectedFormationType.value = formation;
      debugPrint('Formation changed to: $formation');
    } else if (formation == 'Select Formation') {
      selectedFormationType.value = 'Select Formation';
    }
  }

  @override
  void onInit() {
    super.onInit();
    // Initialize with default formation
    selectedFormationType.value = formationOptions[1]; // '4-3-3'
  }
}
