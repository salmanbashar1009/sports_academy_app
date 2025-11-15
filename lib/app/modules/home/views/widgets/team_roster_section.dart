import 'package:bikelog_strive_app/app/data/models/home/player_model.dart';
import 'package:bikelog_strive_app/app/modules/home/views/widgets/team_roaster_card.dart';
import 'package:bikelog_strive_app/app/modules/home/views/widgets/team_roster_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_images.dart';
import '../../controllers/home_controller.dart';
import 'gradient_progress_bar.dart';

class TeamRosterSection extends StatelessWidget {
  const TeamRosterSection({
    super.key,
    required this.controller,
  });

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
            TeamRosterHeader(controller: controller),
            SizedBox(height: 8.h),
            Obx(
                  () => ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: controller.players.length,
                itemBuilder: (context, index) {
                  final player = controller.players[index];

                  return TeamRoasterCard(player: player, controller: controller, index: index, onTap: () {  },);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

