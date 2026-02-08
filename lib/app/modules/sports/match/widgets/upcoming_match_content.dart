import 'package:bikelog_strive_app/app/core/services/storage_service/storage_service.dart';
import 'package:bikelog_strive_app/app/modules/sports/match/controllers/match_controller.dart';
import 'package:bikelog_strive_app/app/modules/sports/match/widgets/match_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../routes/app_pages.dart';

class UpcomingMatchContent extends GetView<MatchController> {
  final bool showViewAll;
  const UpcomingMatchContent({super.key, required this.showViewAll});


  @override
  Widget build(BuildContext context) {
    final storage = StorageService();
    final userRole = storage.userRole;

    return Obx(() {
      if (controller.upcomingMatches.isEmpty) {
        return const Center(child: Text('No upcoming matches'));
      }

      // If showViewAll is true (Home Screen), show max 3. 
      // If false (Match Screen), show all matches.
      final matches = showViewAll
          ? controller.upcomingMatches.take(3).toList()
          : controller.upcomingMatches;

      return Padding(
        padding:  EdgeInsets.symmetric(horizontal: 12.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "🗓️ Upcoming Matches",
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
            Column(
              children: matches.map((match) {
                final dateFormatter = DateFormat('EEE, MMM d \'at\' HH:mm');
                final formattedDate = dateFormatter.format(match.date);

                return MatchCard(
                  clubName: match.teamB,
                  dateLabel: formattedDate,
                  locationLabel: match.locationName,
                  categoryLabel: '${match.sport} - ${match.competition}',
                  buttonTitle: userRole == 'player' ? 'View' : 'View & Edit',
                  onTap: () {
                    Get.toNamed(
                      Routes.UPCOMING_MATCH_VIEW,
                      arguments: {'matchId': match.id},
                    );
                  },
                );
              }).toList(),
            ),
          ],
        ),
      );
    });
  }
}
