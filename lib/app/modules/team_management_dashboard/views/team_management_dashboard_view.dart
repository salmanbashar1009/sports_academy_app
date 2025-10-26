
import 'package:bikelog_strive_app/app/modules/team_management_dashboard/views/widgets/dashboard_app_bar.dart';
import 'package:bikelog_strive_app/app/modules/team_management_dashboard/views/widgets/dashboard_stat_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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
            SizedBox(height: 30.h,),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                spacing: 3.w,
                children: [
                  DashboardStatCard('Total Sessions', '5', Icons.calendar_today_outlined),
                  DashboardStatCard('Active Players', '6', Icons.people_outline),
                  DashboardStatCard('Avg Attendance', '91%', Icons.trending_up),
                ],
              ),
            ),
            SingleChildScrollView(
              child: Padding(
                padding:  EdgeInsets.symmetric(horizontal:  20.w),
                child: Column(
                  children: [

                  ],
                ),
              ),
            )
          ],
        ),
      )
    );
  }
}

