import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/session_card_header.dart';
import 'package:bikelog_strive_app/app/modules/home/player/views/widgets/session_card_player_view.dart';
import 'package:bikelog_strive_app/app/modules/home/player/views/all_sessions_view.dart';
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
              // Use upcoming sessions from controller (already filtered by type and future date)
              final upcomingSessions = controller.upcomingSessions.toList();

              // Sort by date (closest first)
              upcomingSessions.sort((a, b) => a.dateTime.compareTo(b.dateTime));

              // Display only first 3 sessions
              final displayedSessions = upcomingSessions.take(3).toList();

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

              return Column(
                children: [
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: displayedSessions.length,
                    itemBuilder: (context, index) {
                      final session = displayedSessions[index];
                      return SessionCardPlayerView(
                        session: session,
                        index: index,
                      );
                    },
                  ),
                  // View all button
                  if (upcomingSessions.length > 3)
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
                                  sessionType: 'upcoming',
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
