import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/session_card_header.dart';
import 'package:bikelog_strive_app/app/modules/home/player/views/widgets/session_card_player_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../controllers/player_controller.dart';

class UpcomingSessionsSection extends StatelessWidget {
  const UpcomingSessionsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PlayerController>();

    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      color: AppColors.primaryColor,
      elevation: 4,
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

              // Filter only future sessions
              final now = DateTime.now();
              final upcomingSessions = allSessions
                  .where((session) => session.dateTime.isAfter(now))
                  .toList();

              // Sort by date (closest first)
              upcomingSessions.sort((a, b) => a.dateTime.compareTo(b.dateTime));

              if (upcomingSessions.isEmpty) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 24.h),
                  child: Text(
                    'No upcoming sessions',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                  ),
                );
              }

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: upcomingSessions.length,
                itemBuilder: (context, index) {
                  final session = upcomingSessions[index];
                  return SessionCardPlayerView(session: session, index: index);
                },
              );
            }),
          ],
        ),
      ),
    );
  }
}
