import 'package:bikelog_strive_app/app/modules/session_form/controllers/session_form_controller.dart';
import 'package:bikelog_strive_app/app/modules/session_form/views/widgets/player_selection_container.dart';
import 'package:bikelog_strive_app/app/shared_widgets/custom_duration_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/utils.dart';

class TrainingRecoverySection extends StatelessWidget {
  TrainingRecoverySection({super.key});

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
              'Duration (optional)',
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
            SizedBox(height: 4.h),
            Obx(() {
              if (controller.durationError.value.isNotEmpty) {
                return Text(
                  controller.durationError.value,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.red,
                    fontSize: 12.sp,
                  ),
                );
              }
              return SizedBox.shrink();
            }),
          ],
        ),
        Column(
          children: [
            Obx(
              () => Utils.customDropdownContainer(
                context: context,
                title: 'Intensity',
                width: MediaQuery.of(context).size.width * 0.9,
                value: controller.selectedIntensity.value,
                items: controller.intensity,
                onChanged: (value) {
                  controller.selectedIntensity.value = value!;
                  debugPrint('Selected intensity: $value');
                },
              ),
            ),
            SizedBox(height: 4.h),
            Obx(() {
              if (controller.intensityError.value.isNotEmpty) {
                return Text(
                  controller.intensityError.value,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.red,
                    fontSize: 12.sp,
                  ),
                );
              }
              return SizedBox.shrink();
            }),
            SizedBox(height: 8.h),
            Text(
              'Intensity applies to Training only. For Matches leave blank.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 10.sp,
                color: AppColors.greyColor,
              ),
            ),
            SizedBox(height: 16.h),
            controller.selectedSessionType.value != 'Match'
                ? Obx(
                    () => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: () {
                            controller.repeatSession.value =
                                !controller.repeatSession.value;
                            if (!controller.repeatSession.value) {
                              controller.clearRepeatDates();
                            }
                          },
                          child: Row(
                            spacing: 3.w,
                            children: [
                              Icon(
                                controller.repeatSession.value
                                    ? Icons.check_box_rounded
                                    : Icons.check_box_outline_blank_rounded,
                                color: controller.repeatSession.value
                                    ? AppColors.secondaryColor
                                    : AppColors.greyColor,
                                size: 15.r,
                              ),
                              Text(
                                'Repeat session',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.greyColor,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        if (controller.repeatSession.value) ...[
                          SizedBox(height: 12.h),
                          Column(
                            spacing: 10.h,
                            children: [
                              InkWell(
                                onTap: () => controller.pickRepeatDate(context),
                                child: Container(
                                  width: double.infinity,
                                  height: 46.h,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 14.w,
                                  ),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: AppColors.strokeColor,
                                    ),
                                    borderRadius: BorderRadius.circular(10.r),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Add repeat date',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: AppColors.textColor
                                                  .withAlpha(125),
                                            ),
                                      ),
                                      Icon(
                                        Icons.calendar_today_outlined,
                                        color: AppColors.greyColor,
                                        size: 16.r,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              if (controller.repeatDates.isNotEmpty)
                                Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.all(10.h),
                                  decoration: BoxDecoration(
                                    color: AppColors.secondaryColor.withOpacity(
                                      0.05,
                                    ),
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  child: Wrap(
                                    spacing: 8.w,
                                    runSpacing: 8.h,
                                    children: [
                                      ...controller.repeatDates.map((date) {
                                        return Chip(
                                          label: Text(
                                            '${date.day}/${date.month}/${date.year}',
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              color: AppColors.greyColor,
                                            ),
                                          ),
                                          backgroundColor: Colors.white,
                                          side: BorderSide(
                                            color: AppColors.secondaryColor,
                                          ),
                                          onDeleted: () =>
                                              controller.removeRepeatDate(date),
                                        );
                                      }),
                                      if (controller.repeatDates.isNotEmpty)
                                        GestureDetector(
                                          onTap: () =>
                                              controller.clearRepeatDates(),
                                          child: Chip(
                                            label: Text(
                                              'Clear all',
                                              style: TextStyle(
                                                fontSize: 12.sp,
                                                color: Colors.red,
                                              ),
                                            ),
                                            backgroundColor: Colors.white,
                                            side: const BorderSide(
                                              color: Colors.red,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  )
                : SizedBox.shrink(),
          ],
        ),
        SizedBox(height: 4.h),
        Obx(() {
          if (controller.playersError.value.isNotEmpty) {
            return Text(
              controller.playersError.value,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.red,
                fontSize: 12.sp,
              ),
            );
          }
          return SizedBox.shrink();
        }),
        SizedBox(height: 12.h),
        PlayerSelectionContainer(),
        SizedBox(height: 5.h),
      ],
    );
  }
}
