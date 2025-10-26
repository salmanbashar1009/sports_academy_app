
import 'package:bikelog_strive_app/app/modules/home/views/home_view.dart';
import 'package:bikelog_strive_app/app/modules/team_management_dashboard/views/widgets/dashboard_app_bar.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../controllers/team_management_dashboard_controller.dart';

class TeamManagementDashboardView
    extends GetView<TeamManagementDashboardController> {
  const TeamManagementDashboardView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child:Column(
          children: [
            DashboardAppBar(),
           Expanded(child: HomeView())
          ],
        ),
      )
    );
  }
}

