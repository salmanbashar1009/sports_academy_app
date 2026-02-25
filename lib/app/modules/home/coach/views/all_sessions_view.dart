import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/controllers/home_controller.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/coach_parts/session_card_coach.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';

class AllSessionsView extends GetView<HomeController> {
  const AllSessionsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // App bar using Utils
          Utils.buildAppBarTitle(
            context: context,
            title: 'All Sessions',
            subTitle: 'View all upcoming sessions',
            icon: Icons.calendar_today_outlined,
          ),
          // Sessions list
          // Session tab slider
          Padding(
            padding: EdgeInsets.symmetric(vertical: 8.h),
            child: Obx(() {
              final isUpcoming =
                  controller.selectedSessionTab.value == SessionTab.upcoming;
              return Container(
                margin: EdgeInsets.symmetric(horizontal: 16.w),
                padding: EdgeInsets.all(4.h),
                decoration: BoxDecoration(
                  color: AppColors.whiteOpacity,
                  borderRadius: BorderRadius.circular(30.r),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => controller.setSelectedSessionTab(
                          SessionTab.upcoming,
                        ),
                        child: Container(
                          height: 40.h,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isUpcoming
                                ? AppColors.primaryColor
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(30.r),
                          ),
                          child: Text(
                            'Upcoming',
                            style: TextStyle(
                              color: isUpcoming
                                  ? AppColors.textColor
                                  : AppColors.lightGreyColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => controller.setSelectedSessionTab(
                          SessionTab.completed,
                        ),
                        child: Container(
                          height: 40.h,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: !isUpcoming
                                ? AppColors.primaryColor
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(30.r),
                          ),
                          child: Text(
                            'Completed',
                            style: TextStyle(
                              color: !isUpcoming
                                  ? AppColors.textColor
                                  : AppColors.lightGreyColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
          Expanded(
            child: Obx(() {
              final isUpcoming =
                  controller.selectedSessionTab.value == SessionTab.upcoming;

              final allUpcoming = [
                ...controller.upcomingSessions,
                ...controller.trainingSessions,
                ...controller.gymSessions,
                ...controller.recoverySessions,
              ];

              // copy completed into a local list to avoid mutating the observable
              final allCompleted = [...controller.completedSessions];

              final source = isUpcoming ? allUpcoming : allCompleted;

              // Sort a local copy to avoid mutating observable lists during build
              source.sort(
                (a, b) => isUpcoming
                    ? a.dateTime.compareTo(b.dateTime)
                    : b.dateTime.compareTo(a.dateTime),
              );

              if (source.isEmpty) {
                return Center(
                  child: Text(
                    isUpcoming
                        ? 'No upcoming sessions'
                        : 'No completed sessions',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                  ),
                );
              }

              return ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                itemCount: source.length,
                itemBuilder: (context, index) {
                  final session = source[index];
                  return SessionCard(
                    session: session,
                    index: index,
                    controller: controller,
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}
