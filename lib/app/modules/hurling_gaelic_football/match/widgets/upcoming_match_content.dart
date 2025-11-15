// ignore_for_file: deprecated_member_use

import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football/match/widgets/match_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class UpcomingMatchContent extends StatelessWidget {
  const UpcomingMatchContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.primaryColor,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Padding(
          padding: EdgeInsets.all(12.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              /// TITLE
              Text(
                "📅 Upcoming Matches",
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.blackOpacity,
                ),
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
              ...[
                MatchCard(
                  clubName: 'Galway Hurling Club',
                  statusLabel: 'upcoming',
                  statusColor: AppColors.gradientStart.withOpacity(0.2),
                  dateLabel: 'Wed, Oct 8 at 15:00',
                  locationLabel: 'Old Trafford Stadium',
                  categoryLabel: 'Hurling - League',
                  onEdit: () {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(const SnackBar(content: Text('Edit tapped')));
                  },
                  onView: () {
                    Get.toNamed('/upcoming-match-view');
                  },
                  leadingIcon: Icons.sports_baseball,
                ),
                MatchCard(
                  clubName: 'Galway Hurling Club',
                  statusLabel: 'upcoming',
                  statusColor: AppColors.gradientStart.withOpacity(0.2),
                  dateLabel: 'Wed, Oct 8 at 15:00',
                  locationLabel: 'Old Trafford Stadium',
                  categoryLabel: 'Hurling - League',
                  onEdit: () {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(const SnackBar(content: Text('Edit tapped')));
                  },
                  onView: () {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(const SnackBar(content: Text('View tapped')));
                  },
                  leadingIcon: Icons.sports_baseball,
                ),
                MatchCard(
                  clubName: 'Galway Hurling Club',
                  statusLabel: 'upcoming',
                  statusColor: AppColors.gradientStart.withOpacity(0.2),
                  dateLabel: 'Wed, Oct 8 at 15:00',
                  locationLabel: 'Old Trafford Stadium',
                  categoryLabel: 'Hurling - League',
                  // resultLabel: "1-0",
                  onEdit: () {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(const SnackBar(content: Text('Edit tapped')));
                  },
                  onView: () {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(const SnackBar(content: Text('View tapped')));
                  },
                  leadingIcon: Icons.sports_baseball,
                ),
              ].expand((card) => [card, SizedBox(height: 10.h)]),
            ],
          ),
        ),
      ),
    );
  }
}
