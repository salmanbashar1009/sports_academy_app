import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/home_app_bar.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/pending_approvals_pending_section.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/stat_card.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/team_roster_section.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/upcoming_session_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controllers/home_controller.dart';

class HomeView extends StatelessWidget {
  HomeView({super.key});

  final HomeController controller = Get.put(HomeController());

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        HomeAppBar(),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 30.h),

                /// stat tiles row
                StatCardRow(),
                SizedBox(height: 30.h),
                /// session block
                UpcomingSessionSection(controller: controller),
                SizedBox(height: 30.h),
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
