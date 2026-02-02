import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/session_details/views/widgets/session_details_button_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../controllers/session_details_controller.dart';
import 'attendees_section.dart';
import 'media_section.dart';

class TrainingRecoverySessionInfoCard extends StatelessWidget {
  final bool isPlayerView;

  TrainingRecoverySessionInfoCard({super.key, this.isPlayerView = false});

  final SessionDetailsController controller =
      Get.find<SessionDetailsController>();

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 30.h,
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
          constraints: const BoxConstraints(maxWidth: 600),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.strokeColor),
            borderRadius: BorderRadius.circular(6.r),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 14.h,
            children: [
              _buildInfoRow(
                context: context,
                label: 'Date:',
                value: 'Fri, May 10, 9:00 AM',
              ),
              _buildInfoRow(
                context: context,
                label: 'Coach:',
                value: 'Mike Roberts',
              ),
              _buildInfoRow(
                context: context,
                label: 'Location:',
                value: 'Field A, Stadium Complex',
              ),
              _buildInfoRow(
                context: context,
                label: 'Competition:',
                value: 'League',
              ),
              _buildInfoRow(
                context: context,
                label: 'Opponent:',
                value: 'Tiger',
              ),
            ],
          ),
        ),
        AttendeesSection(controller: controller),
        // Notes Section - Read Only Display
        Obx(
          () => Container(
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
                  'Notes/Instruction',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textColor,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  controller.note.value.isEmpty
                      ? 'No notes available...'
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
        ),
        MediaSection(),

        SessionDetailsButtonRow(isPlayerView: isPlayerView),
      ],
    );
  }

  Widget _buildInfoRow({
    required BuildContext context,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
            color: AppColors.textColor,
          ),
        ),
        SizedBox(width: 4.w),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
              color: AppColors.greyColor,
            ),
          ),
        ),
      ],
    );
  }
}
