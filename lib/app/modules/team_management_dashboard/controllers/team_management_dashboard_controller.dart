import 'package:get/get.dart';
import 'package:flutter/material.dart';

class TeamManagementDashboardController extends GetxController {
  //TODO: Implement TeamManagementDashboardController

  var selectedIndex = 0.obs;

  void changeTab(int index) {
    debugPrint('🔄 Tab changed: ${selectedIndex.value} → $index');
    selectedIndex.value = index;
  }
}
