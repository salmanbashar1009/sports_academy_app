import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/home_app_bar.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/coach_parts/pending_approvals_pending_section.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/player_parts/upcoming_session_section_player.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/stat_card.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/coach_parts/team_roster_section.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/coach_parts/upcoming_session_section_coach.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_icons.dart';
import '../controllers/home_controller.dart';

class HomeView extends StatelessWidget {
  HomeView({super.key});

  final HomeController controller = Get.put(HomeController());

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeAppBar(),
        Expanded(
          child: SingleChildScrollView(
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
                SizedBox(height: 16.h,),

                /// stat tiles row : show data based on the user role
                StatCardRow(),
                SizedBox(height: 30.h),

                /// upcoming session block
                 UpcomingSessionSection(controller: controller),
                SizedBox(height: 30.h),
                UpcomingSessionSectionPlayer(controller: controller),  //
                SizedBox(height: 30.h),

                ///
                TeamRosterSection(controller: controller),
                SizedBox(height: 30.h),
                PendingApprovalsPendingSection(),
                SizedBox(height: 12.h),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
