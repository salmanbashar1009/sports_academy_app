import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/home_app_bar.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/coach_parts/pending_approvals_pending_section.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/coach_parts/attendance_summary_section.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/coach_parts/upcoming_session_section_coach.dart';
import 'package:bikelog_strive_app/app/modules/profile_parts/player_request/controllers/player_request_controller.dart';
import 'package:bikelog_strive_app/app/modules/sports/match/widgets/tab_view_matches.dart';
import 'package:bikelog_strive_app/app/modules/sports/match/controllers/match_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../controllers/home_controller.dart';

class HomeView extends StatelessWidget {
  HomeView({super.key});

  final HomeController controller = Get.put(HomeController());

  @override
  Widget build(BuildContext context) {
    // Initialize PlayerRequestController if not already initialized
    if (!Get.isRegistered<PlayerRequestController>()) {
      Get.put(PlayerRequestController());
    }

    // Ensure MatchController is available for the RefreshIndicator to call
    if (!Get.isRegistered<MatchController>()) {
      Get.put(MatchController());
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const HomeAppBar(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              final List<Future> futures = [
                controller.fetchTeamMembers(),
                controller.fetchMatchSessions(),
                controller.fetchAttendanceData(),
              ];
              if (Get.isRegistered<PlayerRequestController>()) {
                futures.add(
                  Get.find<PlayerRequestController>().loadPlayerRequests(),
                );
              }
              if (Get.isRegistered<MatchController>()) {
                futures.add(Get.find<MatchController>().refreshData());
              }
              await Future.wait(futures);
            },
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(0, 0, 0, 20.h),
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 12.h),

                  /// Attendance Summary Header
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '🤾‍♀️ Attendance Summary',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.sp,
                              ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 12.h),

                  /// Attendance data summary
                  const AttendanceSummaryWidget(),
                  SizedBox(height: 20.h),

                  /// Add Session Button
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: GestureDetector(
                      onTap: () => Get.toNamed('/add-new-session'),
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        decoration: BoxDecoration(
                          color: AppColors.secondaryColor,
                          borderRadius: BorderRadius.circular(14.r),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.secondaryColor.withOpacity(0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_circle_outline_rounded,
                              color: Colors.white,
                              size: 24.r,
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              'Add New Session',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Poppins',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 12.h),

                  /// Upcoming Sessions Section
                  UpcomingSessionSection(controller: controller),
                  SizedBox(height: 32.h),

                  /// Matches Section Header
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Text(
                      '🏟️ Matches',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 18.sp,
                      ),
                    ),
                  ),
                  SizedBox(height: 12.h),

                  /// Matches content
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: const TabViewMatches(showViewAll: true),
                  ),
                  SizedBox(height: 32.h),

                  /// Pending Approvals
                  PendingApprovalsPendingSection(),
                  SizedBox(height: 60.h),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
