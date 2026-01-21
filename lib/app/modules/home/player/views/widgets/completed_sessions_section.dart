import 'package:bikelog_strive_app/app/modules/home/player/views/all_sessions_view.dart';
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
                ],
              ),
            ),
            SizedBox(height: 8.h),
            Obx(() {
              // Use completed sessions from controller (already filtered by type and past date)
              final completedSessions = controller.completedSessions.toList();

              // Sort by date (most recent first)
              completedSessions.sort(
                (a, b) => b.dateTime.compareTo(a.dateTime),
              );

              // Display only first 3 sessions
              final displayedSessions = completedSessions.take(3).toList();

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

              return Column(
                children: [
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: displayedSessions.length,
                    itemBuilder: (context, index) {
                      final session = displayedSessions[index];
                      return CompletedSessionCardPlayerView(
                        session: session,
                        index: index,
                      );
                    },
                  ),
                  // View all button
                  if (completedSessions.length > 3)
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 12.h,
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.r),
                              side: BorderSide(
                                color: AppColors.secondaryColor,
                                width: 1.5,
                              ),
                            ),
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AllSessionsView(
                                  sessionType: 'completed',
                                ),
                              ),
                            );
                          },
                          child: Text(
                            'View all',
                            style: TextStyle(
                              color: AppColors.secondaryColor,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}
