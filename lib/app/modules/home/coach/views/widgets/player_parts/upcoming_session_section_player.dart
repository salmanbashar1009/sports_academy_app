
import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/coach_parts/session_card_coach.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/player_parts/session_card_player.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/session_card_header.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/session_icon.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/session_type_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../core/constants/app_colors.dart';
import '../../../controllers/home_controller.dart';


class UpcomingSessionSectionPlayer extends StatelessWidget {
  const UpcomingSessionSectionPlayer({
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
            SessionCardHeader(),
            SizedBox(height: 8.h),
            Obx(() => ListView.builder(
                shrinkWrap: true,
                // ✅ makes it take only the space it needs
                physics: const NeverScrollableScrollPhysics(),
                // ✅ disable inner scroll
                itemCount: controller.sessions.length,
                itemBuilder: (context, index) {
                  final session = controller.sessions[index];
                  return SessionCardPlayer(controller: controller, index: index);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }


}

// SessionCard(
//   session: session,
//   index: index,
//   controller: controller,
// ),



