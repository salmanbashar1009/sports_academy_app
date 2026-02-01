import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../core/utils/utils.dart';
import '../../../../../session_details/controllers/session_details_controller.dart';
import '../../../../../session_details/views/widgets/attendees_section.dart';
import '../../../../../session_details/views/widgets/media_section.dart';

class seasoinCardwidgetss extends StatelessWidget {
  seasoinCardwidgetss({super.key});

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
            color: const Color(0x80FFD6A7),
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
        Utils.customTextFieldWithLabel(
          context: context,
          title: 'Notes/Instruction',
          textColor: AppColors.textColor,
          maxLine: 4,
          hintText: 'No Attachments yet...',
          radius: 6.r,
        ),
        MediaSection(),

        SizedBox(height: 20.h),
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
