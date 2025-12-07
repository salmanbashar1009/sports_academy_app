
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football/upcoming_match_view/views/tabs/roster_attendence.dart';
import 'package:bikelog_strive_app/app/shared_widgets/custom_event_appbar.dart';
import 'package:bikelog_strive_app/app/shared_widgets/dynamic_tab_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/upcoming_match_view_controller.dart';
import '../controllers/lineout_controller.dart';
import 'tabs/lineout_tab.dart';
import 'tabs/instructions_tab.dart';

class UpcomingMatchviewView extends GetView<UpcomingMatchViewController> {
  const UpcomingMatchviewView({super.key});

  @override
  Widget build(BuildContext context) {
    // Register LineoutController when this view is built
    _registerControllers();

    return Scaffold(
      appBar: CustomEventAppbar(
        onBackPressed: () => Navigator.pop(context),
        title: 'vs Galway Hurling Club',
        showCheckmark: true,
        category: 'Soccer',
        matchType: 'League Match',
        status: 'upcoming',
        dateTime: DateTime(2024, 11, 19, 02, 30),
        location: 'Pearse Stadium',
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Obx(
                () => DynamicTabBar(
                  height: 80,
                  tabs: ['Roster &\n Attendance', 'Lineout', 'Instructions'],
                  selectedIndex: controller.selectedTabIndex. value,
                  onTabChanged: (index) {
                    controller.selectedTabIndex.value = index;
                  },
                ),
              ),
            ),
            Obx(
              () => _buildTabContent(controller. selectedTabIndex.value),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  /// Register controllers
  void _registerControllers() {
    // Register LineoutController if it's not already registered
    if (!Get.isRegistered<LineoutController>()) {
      Get.put(LineoutController());
    }
  }

  /// Build different content based on selected tab index
  Widget _buildTabContent(int tabIndex) {
    switch (tabIndex) {
      case 0:
        return RosterAttendanceTab();
      case 1:
        return LineoutTab();
      case 2:
        return InstructionsTab();
      default:
        return _DefaultTab();
    }
  }
}

/// Default/Fallback tab
class _DefaultTab extends StatelessWidget {
  const _DefaultTab();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey[200],
      child: const Center(
        child: Text(
          'No content available',
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}