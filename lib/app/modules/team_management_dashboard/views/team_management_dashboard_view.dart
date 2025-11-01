import 'package:bikelog_strive_app/app/modules/home/views/home_view.dart';
import 'package:bikelog_strive_app/app/modules/onboarding/views/widgets/onboarding_final_page.dart';
import 'package:bikelog_strive_app/app/modules/profile/views/profile_view.dart';
import 'package:bikelog_strive_app/app/modules/sign_in/views/sign_in_view.dart';
import 'package:bikelog_strive_app/app/modules/sign_up/views/sign_up_view.dart';
import 'package:bikelog_strive_app/app/modules/team_management_dashboard/views/widgets/custom_bottom_nav_bar.dart';
import 'package:bikelog_strive_app/app/modules/home/views/widgets/home_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';

import '../controllers/team_management_dashboard_controller.dart';

class TeamManagementDashboardView extends GetView<TeamManagementDashboardController> {
  TeamManagementDashboardView({super.key});

  final pages = [
    HomeView(),
    SignInView(),
    OnboardingFinalPage(),
    HomeView(),
    ProfileView()
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar:  DashboardAppBar(),
      body: Column(
        children: [
          Expanded(child: Obx(() => pages[controller.selectedIndex.value])),
          CustomBottomNavBar(controller: controller),
          SizedBox(height: 8.h,)
        ],
      ),
    );
  }
}
