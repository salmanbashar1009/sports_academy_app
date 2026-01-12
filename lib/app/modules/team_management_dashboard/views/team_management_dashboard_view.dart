import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/home/player/views/player_view.dart';
import 'package:bikelog_strive_app/app/modules/profile/views/profile_view.dart';
import 'package:bikelog_strive_app/app/modules/team_management_dashboard/views/widgets/custom_bottom_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../analytics/views/analytics_view.dart';
import '../../calender/calender/views/calender_view.dart';
// import '../../home/coach/views/home_view.dart';
import '../../team/team_player_&_profile/modules/views/team_modules_view.dart';
import '../controllers/team_management_dashboard_controller.dart';

class TeamManagementDashboardView extends GetView<TeamManagementDashboardController> {
  TeamManagementDashboardView({super.key});

  final pages = [
    // HomeView(),
    PlayerView(),
    CalenderView(),
    TeamModulesView(),
    //NoticeBoardModulesView(),
    AnalyticsView(),

    ProfileView()
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryColor,
      body: Stack(
        children: [
          Obx(() => pages[controller.selectedIndex.value]),
          Positioned(
              left: 0,
              right: 0,
              bottom: 10.h,
              child: CustomBottomNavBar(controller: controller)),
        ],
      ),
    );
  }
}
