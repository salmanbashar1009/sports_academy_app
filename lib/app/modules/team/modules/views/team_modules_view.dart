import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/utils/utils.dart';
import '../../../home/controllers/home_controller.dart';
import '../../../home/views/widgets/team_roaster_card.dart';
import '../controllers/team_modules_controller.dart';

class TeamModulesView extends GetView<TeamModulesController> {
  TeamModulesView({super.key});

  final HomeController homeController = Get.put(HomeController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(70.h),
        child: Utils.buildAppBarTitle(
          context: context,
          title: "Team Calendar",
          iconPath: 'assets/icons/calendericon.png',
        ),
      ),
      body: Obx(() {
        // Obx দিয়ে reactive player list handle করা হচ্ছে
        return ListView.builder(
          padding: EdgeInsets.all(16.w),
          itemCount: homeController.players.length,
          itemBuilder: (context, index) {
            final player = homeController.players[index];
            return TeamRoasterCard(
              player: player,
              controller: homeController,
              index: index,
            );
          },
        );
      }),
    );
  }
}
