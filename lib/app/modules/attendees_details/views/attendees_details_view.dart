import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/attendees_details/views/widgets/attendance_status_widget.dart';
import 'package:bikelog_strive_app/app/modules/attendees_details/views/widgets/coach_action_widget.dart';
import 'package:bikelog_strive_app/app/modules/attendees_details/views/widgets/player_card.dart';
import 'package:bikelog_strive_app/app/modules/attendees_details/views/widgets/quick_filter_widget.dart';
import 'package:bikelog_strive_app/app/shared_widgets/dynamic_tab_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/utils/utils.dart';
import '../controllers/attendees_details_controller.dart';

class AttendeesDetailsView extends GetView<AttendeesDetailsController> {
  const AttendeesDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(AttendeesDetailsController());
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(
            () => Utils.buildAppBarTitle(
              context: context,
              title: 'Match Attendance',
              subTitle: controller.session.value?.title ?? '',
              child: Image.asset(AppIcons.profileHeaderIcon, width: 20.w),
            ),
          ),
          SizedBox(height: 20.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: Column(
              spacing: 20.h,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(
                  () => Text(
                    '${controller.session.value?.datetime != null ? controller.session.value!.formattedDateTime : ''} • ${controller.session.value?.locationName ?? ''}',
                  ),
                ),
                Obx(
                  () => DynamicTabBar(
                    tabs: controller.tabs,
                    selectedIndex: controller.selectedAttendanceTab.value,
                    onTabChanged: (index) =>
                        controller.changeAttendacneTab(index),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Players',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.greyColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Obx(
                      () => Text(
                        '${controller.attendingPlayers.length} attending . ${controller.pendingPlayers.length} pending',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.secondaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 20.h,
                  children: [
                    Obx(() {
                      final players = controller.currentPlayers;
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: players.length,
                        itemBuilder: (context, index) {
                          return PlayerCard(attendance: players[index]);
                        },
                      );
                    }),
                    Obx(
                      () => AttendanceStatusWidget(
                        attendingCount: controller.attendingPlayers.length,
                        notAttendingCount:
                            controller.notAttendingPlayers.length,
                        pendingCount: controller.pendingPlayers.length,
                      ),
                    ),
                    const CoachActionsWidget(),
                    const QuickFiltersWidget(),
                    SizedBox(height: 24.h),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
