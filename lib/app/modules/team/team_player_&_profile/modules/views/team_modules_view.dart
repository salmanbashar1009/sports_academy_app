import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/team/team_player_&_profile/modules/views/widgets/toggle_button_custom.dart';
import 'package:bikelog_strive_app/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../home/coach/controllers/home_controller.dart';
import '../../../../home/coach/views/widgets/coach_parts/team_roaster_card.dart';
import '../../../leader_board/modules/views/leader_board_modules_view.dart';

import '../controllers/team_modules_controller.dart';

class TeamModulesView extends GetView<TeamModulesController> {
  TeamModulesView({super.key});

  final HomeController homeController = Get.put(HomeController());
  final RxBool isMonthView = true.obs;
  final RxString searchQuery = ''.obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        toolbarHeight: 65.h,
        elevation: 2,
        shadowColor: AppColors.strokeColor.withAlpha(150),
        title: Obx(
          () => ToggleButtonTeam(
            isMonthView: isMonthView.value,
            onChanged: (v) {
              isMonthView.value = v;
            },
          ),
        ),
        backgroundColor: AppColors.primaryColor,
        surfaceTintColor: Colors.transparent,
      ),

      body: Obx(() {
        return SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 12.h),

              /// -------------------- Search Bar --------------------
              if (!isMonthView.value)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: TextField(
                    onChanged: (value) {
                      searchQuery.value = value.toLowerCase();
                    },
                    decoration: InputDecoration(
                      hintText: 'Search players...',
                      hintStyle: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 14.sp,
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        color: AppColors.greyColor,
                        size: 20.sp,
                      ),
                      suffixIcon: searchQuery.value.isNotEmpty
                          ? GestureDetector(
                              onTap: () {
                                searchQuery.value = '';
                              },
                              child: Icon(
                                Icons.close,
                                color: AppColors.greyColor,
                                size: 18.sp,
                              ),
                            )
                          : null,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 10.h,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide(
                          color: Color.fromARGB(113, 47, 126, 166),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide(
                          color: Color.fromARGB(113, 47, 126, 166),
                          width: 1.5,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide(
                          color: Color.fromARGB(113, 47, 126, 166),
                        ),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ),

              SizedBox(height: 12.h),

              /// If Month View → Show Leaderboard
              /// If Toggle Off → Show Team Roster
              if (isMonthView.value) ...[
                /// -------------------- Leaderboard Page --------------------
                LeaderBoardModulesView(),
              ] else ...[
                /// -------------------- Player List --------------------
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  itemCount: homeController.players.length,
                  itemBuilder: (context, index) {
                    final sortedPlayers = List.from(homeController.players);
                    sortedPlayers.sort((a, b) => a.name.compareTo(b.name));

                    // Filter players based on search query
                    final filteredPlayers = sortedPlayers
                        .where(
                          (player) => player.name.toLowerCase().contains(
                            searchQuery.value,
                          ),
                        )
                        .toList();

                    if (index >= filteredPlayers.length) {
                      return SizedBox.shrink();
                    }

                    final player = filteredPlayers[index];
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
              ],

              SizedBox(height: 95.h),
            ],
          ),
        );
      }),
    );
  }
}
