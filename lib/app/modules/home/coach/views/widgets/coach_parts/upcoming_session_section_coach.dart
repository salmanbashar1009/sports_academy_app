import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/coach_parts/session_card_coach.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/session_card_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../core/constants/app_colors.dart';
import '../../../../../../routes/app_pages.dart';
import '../../../controllers/home_controller.dart';

class UpcomingSessionSection extends StatelessWidget {
  const UpcomingSessionSection({super.key, required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      color: AppColors.primaryColor,
      child: Padding(
        padding: EdgeInsets.only(top: 12.h),
        child: Column(
          children: [
            SessionCardHeader(
              onViewAll: () {
                // Navigate to view all sessions page
                Get.toNamed(Routes.allSessions);
              },
            ),
            SizedBox(height: 8.h),
            // Session tab slider (Upcoming / Completed)
            Obx(() {
              final isUpcoming =
                  controller.selectedSessionTab.value == SessionTab.upcoming;
              return Container(
                margin: EdgeInsets.symmetric(horizontal: 12.w),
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
                          height: 36.h,
                          decoration: BoxDecoration(
                            color: isUpcoming
                                ? AppColors.primaryColor
                                : AppColors.transparent,
                            borderRadius: BorderRadius.circular(30.r),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Upcoming',
                            style: TextStyle(
                              color: isUpcoming
                                  ? AppColors.textColor
                                  : AppColors.lightGreyColor,
                              fontWeight: isUpcoming
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => controller.setSelectedSessionTab(
                          SessionTab.completed,
                        ),
                        child: Container(
                          height: 36.h,
                          decoration: BoxDecoration(
                            color: !isUpcoming
                                ? AppColors.primaryColor
                                : AppColors.transparent,
                            borderRadius: BorderRadius.circular(30.r),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Completed',
                            style: TextStyle(
                              color: !isUpcoming
                                  ? AppColors.textColor
                                  : AppColors.lightGreyColor,
                              fontWeight: !isUpcoming
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
            SizedBox(height: 8.h),
            Obx(() {
              final isUpcoming =
                  controller.selectedSessionTab.value == SessionTab.upcoming;
              final source = isUpcoming
                  ? controller.upcomingSessions
                  : controller.completedSessions;
              final displaySessions = source.take(3).toList();

              if (displaySessions.isEmpty) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 24.h),
                  child: Text(
                    'No upcoming sessions',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                  ),
                );
              }

              return ListView.builder(
                shrinkWrap: true,
                // ✅ makes it take only the space it needs
                physics: const NeverScrollableScrollPhysics(),
                // ✅ disable inner scroll
                itemCount: displaySessions.length,
                itemBuilder: (context, index) {
                  final session = displaySessions[index];
                  return SessionCard(
                    session: session,
                    index: index,
                    controller: controller,
                  );
                },
              );
            }),
          ],
        ),
      ),
    );
  }
}
