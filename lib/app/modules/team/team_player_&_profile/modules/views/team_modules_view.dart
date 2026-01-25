import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/team/team_player_&_profile/modules/views/widgets/toggle_button_custom.dart';
import 'package:bikelog_strive_app/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../core/utils/utils.dart';

import '../../../../home/coach/controllers/home_controller.dart';
import '../../../../home/coach/views/widgets/coach_parts/team_roaster_card.dart';
import '../../../leader_board/modules/views/leader_board_modules_view.dart';

import '../controllers/team_modules_controller.dart';

class TeamModulesView extends GetView<TeamModulesController> {
  TeamModulesView({super.key});

  final HomeController homeController = Get.put(HomeController());
  final RxBool isMonthView = true.obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        toolbarHeight: 65.h,
       elevation:2,
        shadowColor: AppColors.strokeColor.withAlpha(150),
        title: Obx(()=> ToggleButtonTeam(
          isMonthView: isMonthView.value,
          onChanged: (v) {
            isMonthView.value = v;
          },
        )),
        backgroundColor:AppColors.primaryColor,
        surfaceTintColor: Colors.transparent,
      ),

      body: Obx(() {
        return SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 12.h),

              /// -------------------- Toggle Button --------------------


              SizedBox(height: 12.h),

              /// If Month View → Show Team Roster
              /// If Toggle Off → Show Leaderboard
              if (isMonthView.value) ...[
                /// -------------------- Player List --------------------
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.all(16.w),
                  itemCount: homeController.players.length,
                  itemBuilder: (context, index) {
                    final player = homeController.players[index];
                    return TeamRoasterCard(
                      player: player,
                      controller: homeController,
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
              ] else ...[
                /// -------------------- Leaderboard Page --------------------
                LeaderBoardModulesView(),
              ],

              SizedBox(height: 65.h),
            ],
          ),
        );
      }),
    );
  }
}
