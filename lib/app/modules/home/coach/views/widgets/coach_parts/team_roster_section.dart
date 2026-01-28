import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/coach_parts/team_roaster_card.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/coach_parts/team_roster_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../core/constants/app_colors.dart';
import '../../../../../../routes/app_pages.dart';
import '../../../../../../modules/team_management_dashboard/controllers/team_management_dashboard_controller.dart';
import '../../../controllers/home_controller.dart';

class TeamRosterSection extends StatelessWidget {
  const TeamRosterSection({super.key, required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      color: AppColors.primaryColor,
      child: Padding(
        padding: EdgeInsets.only(top: 12.h),
        child: Column(
          children: [
            TeamRosterHeader(
              controller: controller,
              onViewAll: () {
                // Navigate to team management dashboard and select Team tab
                Get.toNamed(Routes.TEAM_MODULES_VIEW);
                // Set the tab to Team (index 2)
                Future.delayed(const Duration(milliseconds: 100), () {
                  final dashboardController =
                      Get.find<TeamManagementDashboardController>();
                  dashboardController.changeTab(2);
                });
              },
            ),
            SizedBox(height: 8.h),
            Obx(
              () => ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: controller.players.isEmpty
                    ? 0
                    : (controller.players.length > 3
                          ? 3
                          : controller.players.length),
                itemBuilder: (context, index) {
                  final sortedPlayers = List.from(controller.players);
                  sortedPlayers.sort((a, b) => a.name.compareTo(b.name));
                  final player = sortedPlayers[index];

                  return TeamRoasterCard(
                    player: player,
                    controller: controller,
                    index: index,
                    onTap: () {
                      // Navigate to player profile with playerId as query parameter
                      Get.toNamed(
                        '${Routes.PLAYER_PROFILE}?playerId=${player.id}',
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
