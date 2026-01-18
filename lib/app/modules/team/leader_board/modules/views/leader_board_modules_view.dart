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
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: homeController.players.length,
          itemBuilder: (context, index) {
            final player = homeController.players[index];
            return PlayerProfileCardleader(
              player: player,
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
