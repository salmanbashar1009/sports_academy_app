import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../controllers/player_controller.dart';
import 'completed_session_card_player_view.dart';

class CompletedSessionsSection extends StatelessWidget {
  const CompletedSessionsSection({super.key});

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
            /// Completed sessions header
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: Row(
                children: [
                  Row(
                    children: [
                      Text(
                        '✅ ',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontSize: 35.sp,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      Text(
                        'Completed\nSessions',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {},
                    child: Text(
                      'View all',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 8.h),
            Obx(() {
              // Combine match, gym, and recovery sessions
              final allSessions = [
                ...controller.upcomingSessions,
                ...controller.gymSessions,
                ...controller.recoverySessions,
              ];

              // Filter only past sessions (completed)
              final now = DateTime.now();
              final completedSessions = allSessions
                  .where((session) => session.dateTime.isBefore(now))
                  .toList();

              // Sort by date (most recent first)
              completedSessions.sort(
                (a, b) => b.dateTime.compareTo(a.dateTime),
              );

              if (completedSessions.isEmpty) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 24.h),
                  child: Text(
                    'No completed sessions',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                  ),
                );
              }

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: completedSessions.length,
                itemBuilder: (context, index) {
                  final session = completedSessions[index];
                  return CompletedSessionCardPlayerView(
                    session: session,
                    index: index,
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
