import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../home/coach/controllers/home_controller.dart';
import '../controllers/leader_board_modules_controller.dart';
import 'card_widgets.dart'; // PlayerProfileCardleader import

class LeaderBoardModulesView extends GetView<LeaderBoardModulesController> {
  LeaderBoardModulesView({super.key});

  final HomeController homeController = Get.put(HomeController());

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Obx(() {
        // Sort players by attendance (descending)
        final sortedPlayers = List.from(homeController.players);
        sortedPlayers.sort((a, b) => b.attendance.compareTo(a.attendance));

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: sortedPlayers.length,
          itemBuilder: (context, index) {
            final player = sortedPlayers[index];
            return PlayerProfileCardleader(
              player: player,
              position: index + 1,
              trainingAttendance:
                  player.attendance * 0.95, // Calculate based on overall
              matchAttendance: player.attendance * 0.92,
              gymAttendance: player.attendance * 0.88,
              onTap: () {
                // Navigate to player details page
              },
            );
          },
        );
      }),
    );
  }
}
