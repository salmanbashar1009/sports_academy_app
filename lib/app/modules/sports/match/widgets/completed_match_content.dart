// ignore_for_file: deprecated_member_use

import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/sports/match/widgets/match_card.dart';
import 'package:bikelog_strive_app/app/modules/sports/match/controllers/match_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../core/services/storage_service/storage_service.dart';
import '../../../../routes/app_pages.dart';

class CompletedMatchContent extends StatelessWidget {
  final bool showViewAll;
  final int? maxItems;

  const CompletedMatchContent({
    super.key,
    this.showViewAll = false,
    this.maxItems,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MatchController>();
    final storage = StorageService();
    final userRole = storage.userRole;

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
                "✅ Completed Matches",
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.blackOpacity,
                ),
              ),
              if (showViewAll)
                TextButton(
                  onPressed: () {
                    Get.toNamed(Routes.MATCH);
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
            "Completed matches from your team",
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w400,
              color: AppColors.blackOpacity.withOpacity(0.7),
            ),
          ),

          SizedBox(height: 12.h),

          /// MATCH LIST
          Obx(() {
            if (controller.completedMatches.isEmpty) {
              return Padding(
                padding: EdgeInsets.all(20.r),
                child: Text(
                  'No completed matches',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.blackOpacity.withOpacity(0.5),
                  ),
                ),
              );
            }

            // If showViewAll is true (Home Screen), show max 3.
            // If false (Match Screen), show all matches.
            final displayMatches = showViewAll
                ? controller.completedMatches.take(3).toList()
                : controller.completedMatches;

            return Column(
              children: displayMatches.map((match) {
                final dateFormatter = DateFormat('EEE, MMM d \'at\' HH:mm');
                final formattedDate = dateFormatter.format(match.date);

                return Padding(
                  padding: EdgeInsets.only(bottom: 10.h),
                  child: MatchCard(
                    clubName: match.teamB,
                    statusLabel: 'completed',
                    statusColor: AppColors.gradientEnd.withOpacity(0.2),
                    dateLabel: formattedDate,
                    locationLabel: match.locationName,
                    categoryLabel: '${match.sport} - ${match.competition}',
                    resultLabel: match.result,
                    buttonTitle: userRole == 'player' ? 'View' : 'View & Edit',
                    buttonColor: AppColors.completedMatchViewButtonBg,
                    onTap: () {
                      // Note: COMPLETED_MATCH route is defined in app_routes.dart
                      Get.toNamed(Routes.COMPLETED_MATCH);
                    },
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
