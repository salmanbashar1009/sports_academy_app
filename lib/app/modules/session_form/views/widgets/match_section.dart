import 'package:bikelog_strive_app/app/modules/session_form/controllers/session_form_controller.dart';
import 'package:bikelog_strive_app/app/modules/session_form/views/widgets/player_selection_container.dart';
import 'package:bikelog_strive_app/app/shared_widgets/custom_duration_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/utils.dart';

class MatchSection extends StatelessWidget {
  MatchSection({super.key});

  final controller = Get.find<SessionFormController>();

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 20.h,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Duration',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: 16.sp,
                color: AppColors.greyColor,
              ),
            ),
            SizedBox(height: 8.h),
            InkWell(
              onTap: () async {
                final duration = await showDialog<int>(
                  context: context,
                  builder: (BuildContext context) {
                    return CustomDurationPicker();
                  },
                );
                if (duration != null) {
                  controller.selectedDuration.value = duration;
                }
              },
              child: Container(
                height: 46.h,
                padding: EdgeInsets.symmetric(horizontal: 14.w),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.strokeColor),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Obx(() {
                      final totalMinutes = controller.selectedDuration.value;
                      String display = 'Select Duration';
                      if (totalMinutes > 0) {
                        final hours = totalMinutes ~/ 60;
                        final minutes = totalMinutes % 60;
                        if (hours > 0 && minutes > 0) {
                          display = '$hours h $minutes m';
                        } else if (hours > 0) {
                          display = '$hours ${hours == 1 ? 'hour' : 'hours'}';
                        } else if (minutes > 0) {
                          display = '$minutes minutes';
                        }
                      }
                      return Text(
                        display,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textColor.withAlpha(125),
                        ),
                      );
                    }),
                    Icon(
                      Icons.access_time_outlined,
                      color: AppColors.greyColor,
                      size: 16.r,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        Utils.customTextFieldWithLabel(
          controller: controller.opponentTeamController,
          context: context,
          title: 'Opponent',
          hintText: 'Enter opponent team name',
        ),
        SizedBox(height: 4.h),
        Obx(() {
          if (controller.opponentError.value.isNotEmpty) {
            return Text(
              controller.opponentError.value,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.red,
                fontSize: 12.sp,
              ),
            );
          }
          return SizedBox.shrink();
        }),
        SizedBox(height: 12.h),
        Obx(
          () => Utils.customDropdownContainer(
            context: context,
            title: "Competition",
            value: controller.selectedCompetition.value,
            items: controller.competitions,
            onChanged: (value) {
              controller.selectedCompetition.value = value!;
            },
          ),
        ),
        PlayerSelectionContainer(),
      ],
    );
  }
}
