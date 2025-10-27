import 'package:bikelog_strive_app/app/modules/home/views/home_view.dart';
import 'package:bikelog_strive_app/app/modules/onboarding/views/widgets/onboarding_final_page.dart';
import 'package:bikelog_strive_app/app/modules/sign_in/views/sign_in_view.dart';
import 'package:bikelog_strive_app/app/modules/sign_up/views/sign_up_view.dart';
import 'package:bikelog_strive_app/app/modules/team_management_dashboard/views/widgets/custom_bottom_nav_bar.dart';
import 'package:bikelog_strive_app/app/modules/team_management_dashboard/views/widgets/dashboard_app_bar.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../controllers/team_management_dashboard_controller.dart';

class TeamManagementDashboardView extends GetView<TeamManagementDashboardController> {
  TeamManagementDashboardView({super.key});

  final pages = [
    HomeView(),
    SignInView(),
    OnboardingFinalPage(),
    HomeView(),
    SignUpView(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const DashboardAppBar(),
      body: SafeArea(
        child: Obx(()=>Stack(
          // fit: StackFit.expand,
          children: [
            pages[controller.selectedIndex.value],
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: CustomBottomNavBar(controller: controller),
            ),
          ],
        )),
      ),
    );
  }
}
