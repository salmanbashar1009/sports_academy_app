import 'package:bikelog_strive_app/app/modules/team/team_player_&_profile/modules/views/profile_view_team.dart';
import 'package:bikelog_strive_app/app/modules/team/team_player_&_profile/modules/views/widgets/toggle_button_custom.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../core/utils/utils.dart';



import '../../../../home/coach/controllers/home_controller.dart';
import '../../../../home/coach/views/widgets/coach_parts/team_roaster_card.dart';
import '../../../../home/coach/views/widgets/coach_parts/team_roster_header.dart';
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
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(70.h),
        child: Utils.buildAppBarTitle(
          context: context,
          spacing: 20,
          title: "Team (all Players)",
          iconPath: 'assets/icons/calendericon.png',
        ),
      ),

      body: Obx(() {
        return Column(
          children: [
            SizedBox(height: 12.h),

            /// -------------------- Toggle Button --------------------
            ToggleButtonTeam(
              isMonthView: isMonthView.value,
              onChanged: (v) {
                isMonthView.value = v;
              },
            ),

            SizedBox(height: 12.h),

            /// If Month View → Show Team Roster
            /// If Toggle Off → Show Leaderboard
            if (isMonthView.value) ...[
              /// -------------------- Team Roster Header --------------------
              TeamRosterHeader(controller: homeController),

              SizedBox(height: 12.h),

              /// -------------------- Player List --------------------
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.all(16.w),
                  itemCount: homeController.players.length,
                  itemBuilder: (context, index) {
                    final player = homeController.players[index];
                    return TeamRoasterCard(
                      player: player,
                      controller: homeController,
                      index: index,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ProfileViewTeam(),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ] else ...[
              /// -------------------- Leaderboard Page --------------------
               Expanded(
                child: LeaderBoardModulesView(),
              ),
            ],

            SizedBox(height: 65.h),
          ],
        );
      }),
    );
  }
}
