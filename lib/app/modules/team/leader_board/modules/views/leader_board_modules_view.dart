import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../coach/controllers/home_controller.dart';
import '../../../../coach/views/widgets/team_roster_header.dart';
import '../controllers/leader_board_modules_controller.dart';
import 'card_widgets.dart'; // PlayerProfileCardleader import

class LeaderBoardModulesView extends GetView<LeaderBoardModulesController> {
  LeaderBoardModulesView({super.key});

  final HomeController homeController = Get.put(HomeController());

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Leaderboard Header
        TeamRosterHeader(controller: homeController),

        const SizedBox(height: 10),

        // Player List
        Expanded(
          child: Obx(() {
            return ListView.builder(
              padding: const EdgeInsets.all(16),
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
        ),
      ],
    );
  }
}
