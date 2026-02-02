import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/constants/app_images.dart';
import 'package:bikelog_strive_app/app/modules/session_details/views/widgets/attendees_section.dart';
import 'package:bikelog_strive_app/app/modules/session_details/views/widgets/session_details_button_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../controllers/session_details_controller.dart';
import 'media_section.dart';

class MatchSessionInfoCard extends StatelessWidget {
  final bool isPlayerView;

  MatchSessionInfoCard({super.key, this.isPlayerView = false});

  final SessionDetailsController controller =
      Get.find<SessionDetailsController>();

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Column(
        spacing: 30.h,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 7.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6.r),
              border: Border.all(color: AppColors.strokeColor),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Teams and Score
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildTeam(
                      context: context,
                      logo: AppImages.onboardingThird,
                      name: controller.teamName.value.isEmpty
                          ? 'Team'
                          : controller.teamName.value,
                    ),
                    Text(
                      controller.matchResult.value.isEmpty
                          ? '0-0'
                          : '0-0', // You can parse actual score from matchResult if needed
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textColor,
                      ),
                    ),
                    _buildTeam(
                      context: context,
                      logo: AppImages.onboardingThird,
                      name: controller.opponentTeamName.value.isEmpty
                          ? 'Opponent'
                          : controller.opponentTeamName.value,
                    ),
                  ],
                ),
                SizedBox(height: 20.h),
                const Divider(color: Color(0xFFE6EEF8)),
                SizedBox(height: 16.h),
                // Match Details
                _buildDetail(
                  context: context,
                  label: 'Date:',
                  value: controller.dateTime.value != null
                      ? _formatDateTime(controller.dateTime.value!)
                      : 'Not set',
                ),
                _buildDetail(
                  context: context,
                  label: 'Coach:',
                  value: 'Coach', // Add coach field in API
                ),
                _buildDetail(
                  context: context,
                  label: 'Location:',
                  value: controller.locationName.value.isEmpty
                      ? 'No location'
                      : controller.locationName.value,
                ),
                _buildDetail(
                  context: context,
                  label: 'Competition:',
                  value: controller.competition.value.isEmpty
                      ? 'No competition'
                      : _formatCompetition(controller.competition.value),
                ),
                _buildDetail(
                  context: context,
                  label: 'Opponent:',
                  value: controller.opponentTeamName.value.isEmpty
                      ? 'TBD'
                      : controller.opponentTeamName.value,
                ),
              ],
            ),
          ),
          AttendeesSection(controller: controller),
          // Notes Section - Read Only Display
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.strokeColor),
              borderRadius: BorderRadius.circular(6.r),
              color: AppColors.primaryColor,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Notes / Instructions',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textColor,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  controller.note.value.isEmpty
                      ? 'No Attachments yet...'
                      : controller.note.value,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: controller.note.value.isEmpty
                        ? AppColors.greyColor
                        : AppColors.textColor,
                  ),
                ),
              ],
            ),
          ),
          MediaSection(),
          SessionDetailsButtonRow(isPlayerView: isPlayerView),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    String day = days[dateTime.weekday - 1];
    String month = months[dateTime.month - 1];
    String hour = dateTime.hour > 12
        ? '${dateTime.hour - 12}'
        : '${dateTime.hour}';
    String minute = dateTime.minute.toString().padLeft(2, '0');
    String period = dateTime.hour >= 12 ? 'PM' : 'AM';

    return '$day, $month ${dateTime.day}, $hour:$minute $period';
  }

  String _formatCompetition(String competition) {
    // Convert API format to display format
    switch (competition.toLowerCase()) {
      case 'challengegame':
        return 'Challenge Game';
      case 'league':
        return 'League';
      case 'championship':
        return 'Championship';
      case 'cup':
        return 'Cup';
      default:
        return competition;
    }
  }

  Widget _buildTeam({
    required BuildContext context,
    required String logo,
    required String name,
  }) {
    return Column(
      children: [
        Container(
          width: 36.w,
          height: 36.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            color: AppColors.secondaryColor.withAlpha(30),
          ),
          child: Icon(
            Icons.sports_soccer,
            color: AppColors.secondaryColor,
            size: 20.r,
          ),
        ),

        SizedBox(height: 8.h),
        Text(
          name,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textColor,
          ),
        ),
      ],
    );
  }

  Widget _buildDetail({
    required BuildContext context,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: AppColors.textColor,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: AppColors.greyColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
