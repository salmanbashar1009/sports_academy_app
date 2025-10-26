import 'package:get/get.dart';

class TeamManagementDashboardController extends GetxController {
  //TODO: Implement TeamManagementDashboardController

  var selectedIndex = 0.obs;

  void changeTab(int index) {
    selectedIndex.value = index;
  }
}
