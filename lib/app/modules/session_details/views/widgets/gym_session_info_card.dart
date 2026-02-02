import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/session_details/views/widgets/attendees_section.dart';
import 'package:bikelog_strive_app/app/modules/session_details/views/widgets/exercise_multi_select_container.dart';
import 'package:bikelog_strive_app/app/modules/session_details/views/widgets/gym_location_card.dart';
import 'package:bikelog_strive_app/app/modules/session_details/views/widgets/media_section.dart';
import 'package:bikelog_strive_app/app/shared_widgets/button_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/utils/utils.dart';
import '../../controllers/session_details_controller.dart';

class GymSessionInfoCard extends StatelessWidget {
  final bool isPlayerView;

  GymSessionInfoCard({super.key, this.isPlayerView = false});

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
                value: 'Fri, May 10',
              ),
              _buildInfoRow(context: context, label: 'Time:', value: '9:00 AM'),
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
                label: 'Duration (minutes):',
                value: '45',
              ),
            ],
          ),
        ),
        AttendeesSection(controller: controller),
        GymLocationCard(name: ''),
        ExerciseMultiSelectContainer(),

        Column(
          spacing: 10.h,
          children: [
            Row(
              spacing: 10.w,
              children: [
                Icon(
                  Icons.sticky_note_2_outlined,
                  size: 20.r,
                  color: AppColors.greyColor,
                ),
                Text(
                  'Notes',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(color: AppColors.textColor),
                ),
              ],
            ),
            Utils.customTextFieldWithLabel(
              context: context,
              hintText: 'Session logged and counted in analytics.',
              maxLine: 3,
              textColor: AppColors.textColor,
              radius: 12.r,
            ),
          ],
        ),
        MediaSection(),
        if (!isPlayerView) ButtonRow(),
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
