import 'package:bikelog_strive_app/app/modules/sports/upcoming_match_view/views/tabs/instructions_tab.dart';
import 'package:bikelog_strive_app/app/modules/sports/upcoming_match_view/views/tabs/lineout_tab.dart';
import 'package:bikelog_strive_app/app/modules/sports/upcoming_match_view/views/tabs/roster_attendence.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../shared_widgets/custom_event_appbar.dart';
import '../../../../shared_widgets/dynamic_tab_bar.dart';
import '../controllers/lineout_controller.dart';
import '../controllers/upcoming_match_view_controller.dart';

class UpcomingMatchView extends GetView<UpcomingMatchViewController> {
  const UpcomingMatchView({super.key});

  @override
  Widget build(BuildContext context) {
    // Register controllers lazily before building UI
    _registerControllers();

    return Scaffold(
      body: Column(
        children: [
          Obx(() {
            return CustomEventAppbar(
              onBackPressed: () => Navigator.pop(context),
              title: controller.isLoading.value
                  ? 'vs Opponent Team Name'
                  : 'vs ${controller.opponentTeamName.value}',
              showCheckmark: true,
            );
          }),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => controller.refreshData(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    Obx(() {
                      if (controller.isLoading.value) {
                        return Skeletonizer(
                          effect: ShimmerEffect(
                            baseColor: Colors.grey[300]!,
                            highlightColor: Colors.grey[100]!,
                          ),
                          child: _buildMatchInfoCard(
                            category: 'Sport',
                            matchType: 'Match Type',
                            status: 'upcoming',
                            dateTime: DateTime.now(),
                            location: 'Stadium Name',
                          ),
                        );
                      }

                      return _buildMatchInfoCard(
                        category: controller.sport.value,
                        matchType: controller.competition.value,
                        status: controller.status.value, //'upcoming',
                        dateTime: controller.dateTime.value ?? DateTime.now(),
                        location: controller.locationName.value,
                      );
                    }),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Obx(
                        () => DynamicTabBar(
                          height: 80,
                          tabs: const [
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
                    16.verticalSpace,
                    Obx(
                      () => _buildTabContent(controller.selectedTabIndex.value),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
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

  Widget _buildMatchInfoCard({
    required String category,
    required String matchType,
    required String status,
    required DateTime dateTime,
    required String location,
  }) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4EC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFE5D9), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(category, style: const TextStyle(fontSize: 14, color: AppColors.greyColor)),
              const Text('•', style: TextStyle(color: AppColors.greyColor)),
              Text(matchType, style: const TextStyle(fontSize: 14, color: AppColors.greyColor)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.secondaryColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  status,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.secondaryColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.calendar_today, size: 16, color: AppColors.greyColor),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  DateFormat('EEEE, MMMM d, yyyy \'at\' HH:mm').format(dateTime),
                  style: const TextStyle(fontSize: 14, color: AppColors.textColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.location_on, size: 16, color: AppColors.greyColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  location,
                  style: const TextStyle(fontSize: 14, color: AppColors.textColor),
                  softWrap: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTabContent(int tabIndex) {
    switch (tabIndex) {
      case 0:
        return const RosterAttendanceTab();
      case 1:
        return LineoutTab();
      case 2:
        return InstructionsTab();
      default:
        return const _DefaultTab();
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
