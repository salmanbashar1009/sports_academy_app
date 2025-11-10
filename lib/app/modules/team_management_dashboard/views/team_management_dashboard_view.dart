import 'package:bikelog_strive_app/app/modules/home/views/home_view.dart';
import 'package:bikelog_strive_app/app/modules/onboarding/views/widgets/onboarding_final_page.dart';
import 'package:bikelog_strive_app/app/modules/profile/views/profile_view.dart';
import 'package:bikelog_strive_app/app/modules/auth/sign_in/views/sign_in_view.dart';
import 'package:bikelog_strive_app/app/modules/team_management_dashboard/views/widgets/custom_bottom_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';

import '../../calender/calender/views/calender_view.dart';
import '../controllers/team_management_dashboard_controller.dart';

class TeamManagementDashboardView extends GetView<TeamManagementDashboardController> {
  TeamManagementDashboardView({super.key});

  final pages = [
    HomeView(),
    CalenderView(),
    OnboardingFinalPage(),
    HomeView(),
    ProfileView()
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar:  DashboardAppBar(),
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
