import 'package:bikelog_strive_app/app/modules/sports/upcoming_match_view/views/tabs/roster_attendence.dart';
import 'package:bikelog_strive_app/app/shared_widgets/custom_event_appbar.dart';
import 'package:bikelog_strive_app/app/shared_widgets/dynamic_tab_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../controllers/upcoming_match_view_controller.dart';
import '../controllers/lineout_controller.dart';
import 'tabs/lineout_tab.dart';
import 'tabs/instructions_tab.dart';


class UpcomingMatchview extends GetView<UpcomingMatchViewController> {
  const UpcomingMatchview({super.key});

  @override
  Widget build(BuildContext context) {
    // Register LineoutController when this view is built
    _registerControllers();

    return Scaffold(
      body: Column(
        children: [
          Obx(() {
            // --- KEY CHANGE: Replace CircularProgressIndicator with Skeletonizer ---
            if (controller.isLoading.value) {
              // Wrap a skeleton version of your app bar with the Skeletonizer
              return Skeletonizer(
                // You can enable effect switching for a cool look
                effect: ShimmerEffect(
                  baseColor: Colors.grey[300]!,
                  highlightColor: Colors.grey[100]!,
                ),
                // We provide a dummy version of the CustomEventAppbar
                // The skeletonizer will use this structure to create the loading effect.
                child: CustomEventAppbar(
                  // Provide a dummy function and placeholder text
                  onBackPressed: () {},
                  title: 'vs Opponent Team Name',
                  showCheckmark: true,
                  category: 'Sport',
                  matchType: 'Match Type',
                  status: 'upcoming',
                  dateTime: DateTime.now(),
                  location: 'Stadium Name',
                ),
              );
            }
            // --- END OF KEY CHANGE ---

            // Once data is loaded, build the CustomEventAppbar with dynamic data
            return CustomEventAppbar(
              onBackPressed: () => Navigator.pop(context),
              title: 'vs ${controller.opponentTeamName.value}',
              showCheckmark: true,
              category: controller.sport.value,
              matchType: controller.competition.value,
              status: 'upcoming',
              dateTime: controller.dateTime.value ?? DateTime.now(),
              location: controller.locationName.value,
            );
          }),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Obx(
                      () => DynamicTabBar(
                        height: 80,
                        tabs: [
                          'Roster &\n Attendance',
                          'Lineout',
                          'Instructions',
                        ],
                        selectedIndex: controller.selectedTabIndex.value,
                        onTabChanged: (index) {
                          controller.selectedTabIndex.value = index;
                        },
                      ),
                    ),
                  ),
                  Obx(
                    () => _buildTabContent(controller.selectedTabIndex.value),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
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
        child: Text('No content available', style: TextStyle(fontSize: 18)),
      ),
    );
  }
}
