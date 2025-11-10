import 'package:get/get.dart';

class UpcomingMatchViewController extends GetxController {
  // Observable variable for selected tab
  final Rx<String> selectedTab = Rx<String>('Roster & Attendance');

  @override
  void onInit() {
    super.onInit();
    // Initialize with default tab
    selectedTab.value = 'Roster & Attendance';
  }

  // Method to change selected tab
  void changeTab(String tab) {
    selectedTab.value = tab;
  }

  // Method to get content based on selected tab
  String getTabContent() {
    switch (selectedTab.value) {
      case 'Roster & Attendance':
        return 'Roster & Attendance Content';
      case 'Lineout':
        return 'Lineout Content';
      case 'Instructions':
        return 'Instructions Content';
      default:
        return 'Unknown Tab';
    }
  }
}