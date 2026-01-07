import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/coach_parts/session_card_coach.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/session_card_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../core/constants/app_colors.dart';
import '../../../controllers/home_controller.dart';

class UpcomingSessionSection extends StatelessWidget {
  const UpcomingSessionSection({super.key, required this.controller});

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
            Obx(() {
              // Combine match, gym, and recovery sessions
              final allSessions = [
                ...controller.upcomingSessions,
                ...controller.gymSessions,
                ...controller.recoverySessions,
              ];

              // Sort by date (newest first)
              allSessions.sort((a, b) => b.dateTime.compareTo(a.dateTime));

              return ListView.builder(
                shrinkWrap: true,
                // ✅ makes it take only the space it needs
                physics: const NeverScrollableScrollPhysics(),
                // ✅ disable inner scroll
                itemCount: allSessions.length,
                itemBuilder: (context, index) {
                  final session = allSessions[index];
                  return SessionCard(
                    session: session,
                    index: index,
                    controller: controller,
                  );
                },
              );
            }),
          ],
        ),
      ),
    );
  }
}
