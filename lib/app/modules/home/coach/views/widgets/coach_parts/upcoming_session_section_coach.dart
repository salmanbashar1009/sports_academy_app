import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/coach_parts/session_card_coach.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/coach_parts/session_tab_slider.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/session_card_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

// import '../../../../../../routes/app_pages.dart'; // Removed to avoid circular dependency
import '../../../controllers/home_controller.dart';

class UpcomingSessionSection extends StatelessWidget {
  const UpcomingSessionSection({super.key, required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        child: Column(
          children: [
            SessionCardHeader(
              onViewAll: () {
                Get.toNamed('/all-sessions');
              },
            ),
            SizedBox(height: 16.h),

            // Session tab slider (Upcoming / Completed)
            const SessionTabSlider(),

            SizedBox(height: 16.h),

            Obx(() {
              final isUpcoming =
                  controller.selectedSessionTab.value == SessionTab.upcoming;
              final source = isUpcoming
                  ? controller.upcomingSessions
                  : controller.completedSessions;
              final displaySessions = source.take(3).toList();

              if (displaySessions.isEmpty) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 40.h),
                  child: Column(
                    children: [
                      Icon(
                        Icons.event_busy_rounded,
                        size: 48.r,
                        color: Colors.grey[300],
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        isUpcoming
                            ? 'No upcoming sessions'
                            : 'No completed sessions',
                        style: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                itemCount: displaySessions.length,
                separatorBuilder: (context, index) =>
                    Divider(height: 1.h, color: Colors.grey[100]),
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
