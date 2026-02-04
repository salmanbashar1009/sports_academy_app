import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/home_app_bar.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/coach_parts/pending_approvals_pending_section.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/coach_parts/attendance_summary_section.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/coach_parts/upcoming_session_section_coach.dart';
import 'package:bikelog_strive_app/app/modules/profile_parts/player_request/controllers/player_request_controller.dart';
import 'package:bikelog_strive_app/app/modules/sports/match/widgets/tab_view_matches.dart';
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
    Get.find<PlayerRequestController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeAppBar(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              await controller.fetchMatchSessions();
              await controller.fetchAttendanceData();
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 30.h),

                  /// attendance summary title
                  Padding(
                    padding: EdgeInsets.only(left: 10.w),
                    child: Text(
                      '🤾‍♀️Attendance Summary',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),

                  /// stat tiles row : show data based on the user role
                  AttendanceSummaryWidget(),
                  SizedBox(height: 30.h),

                  /// upcoming session block
                  UpcomingSessionSection(controller: controller),
                  SizedBox(height: 30.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: const TabViewMatches(showViewAll: true),
                  ),
                  SizedBox(height: 30.h),
                  PendingApprovalsPendingSection(),
                  SizedBox(height: 100.h),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
