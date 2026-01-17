import 'package:flutter/material.dart';
import 'package:get/get.dart';

class InviteMembersController extends GetxController {
  // Implement InviteMembersController

  var selectedRole = 'Coach'.obs;
  final List<String> roles = ['Coach', 'Player', 'Selector', 'KitMan', 'Stat', 'StrengthCoach'];

  /// tab bar state managers
  var tabBarSelectedIndex = 0.obs;

  void onTabSelected(int index) {
    tabBarSelectedIndex.value = index;
    debugPrint('Selected Invite Mebmer Tab: $index');
  }

}
