// ignore_for_file: deprecated_member_use

import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/sports/match/widgets/match_card.dart';
import 'package:bikelog_strive_app/app/modules/sports/match/controllers/match_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class UpcomingMatchContent extends StatelessWidget {
  final bool showViewAll;
  final int? maxItems;

  const UpcomingMatchContent({
    super.key,
    this.showViewAll = false,
    this.maxItems,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MatchController>();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// TITLE WITH VIEW ALL BUTTON
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "📅 Upcoming Matches",
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.blackOpacity,
                ),
              ),
              if (showViewAll)
                TextButton(
                  onPressed: () {
                    Get.toNamed('/match');
                  },
                  child: Text(
                    'View all',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.secondaryColor,
                    ),
                  ),
                ),
            ],
          ),

          SizedBox(height: 5.h),

          /// SUBTITLE
          Text(
            "Scheduled matches for your team",
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w400,
              color: AppColors.blackOpacity.withOpacity(0.7),
            ),
          ),

          SizedBox(height: 12.h),

          /// MATCH LIST
          Obx(() {
            if (controller.upcomingMatches.isEmpty) {
              return Padding(
                padding: EdgeInsets.all(20.r),
                child: Text(
                  'No upcoming matches',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.blackOpacity.withOpacity(0.5),
                  ),
                ),
              );
            }

            final displayMatches = maxItems != null
                ? controller.upcomingMatches.take(maxItems!).toList()
                : controller.upcomingMatches;

            return Column(
              children: displayMatches.map((match) {
                final dateFormatter = DateFormat('EEE, MMM d \'at\' HH:mm');
                final formattedDate = dateFormatter.format(match.date);

                return Padding(
                  padding: EdgeInsets.only(bottom: 10.h),
                  child: MatchCard(
                    clubName: match.teamB,
                    statusLabel: 'upcoming',
                    statusColor: AppColors.gradientStart.withOpacity(0.2),
                    dateLabel: formattedDate,
                    locationLabel: match.locationName,
                    categoryLabel: 'Soccer - League',
                    onTap: () {
                      Get.toNamed(
                        '/upcoming-match-view',
                        arguments: {'matchId': match.id},
                      );
                    },
                    // onView: () {
                    //   ScaffoldMessenger.of(context).showSnackBar(
                    //     const SnackBar(
                    //       backgroundColor: Colors.black45,
                    //       content: Text('View tapped'),
                    //     ),
                    //   );
                    // },
                    leadingIcon: Icons.sports_baseball,
                  ),
                );
              }).toList(),
            );
          }),
        ],
      ),
    );
  }
}
