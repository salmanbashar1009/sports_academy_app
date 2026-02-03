import 'package:bikelog_strive_app/app/modules/sports/upcoming_match_view/views/tabs/instructions_tab.dart';
import 'package:bikelog_strive_app/app/modules/sports/upcoming_match_view/views/tabs/lineout_tab.dart';
import 'package:bikelog_strive_app/app/modules/sports/upcoming_match_view/views/tabs/roster_attendence.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../shared_widgets/custom_event_appbar.dart';
import '../../../../shared_widgets/dynamic_tab_bar.dart';
import '../controllers/lineout_controller.dart';
import '../controllers/upcoming_match_view_controller.dart';

class UpcomingMatchview extends GetView<UpcomingMatchViewController> {
  const UpcomingMatchview({super.key});

  @override
  Widget build(BuildContext context) {
    // Register controllers lazily before building UI
    _registerControllers();

    return Scaffold(
      body: Column(
        children: [
          Obx(() {
            if (controller.isLoading.value) {
              return Skeletonizer(
                effect: ShimmerEffect(
                  baseColor: Colors.grey[300]!,
                  highlightColor: Colors.grey[100]!,
                ),
                child: CustomEventAppbar(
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

            return Stack(
              children: [
                CustomEventAppbar(
                  onBackPressed: () => Navigator.pop(context),
                  title: 'vs ${controller.opponentTeamName.value}',
                  showCheckmark: true,
                  category: controller.sport.value,
                  matchType: controller.competition.value,
                  status: 'upcoming',
                  dateTime: controller.dateTime.value ?? DateTime.now(),
                  location: controller.locationName.value,
                ),
                Positioned(
                  top: 50,
                  right: 16,
                  child: GestureDetector(
                    onTap: () {
                      Get.defaultDialog(
                        title: 'Delete Session',
                        middleText:
                            'Are you sure you want to delete this session?',
                        textConfirm: 'Delete',
                        textCancel: 'Cancel',
                        confirmTextColor: Colors.white,
                        buttonColor: Colors.red,
                        onConfirm: () {
                          Get.back();
                          controller.deleteSession();
                        },
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red.withOpacity(0.8),
                      ),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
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

  void _registerControllers() {
    // Lazy put: only create LineoutController when needed
    Get.lazyPut<LineoutController>(() => LineoutController());
  }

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
