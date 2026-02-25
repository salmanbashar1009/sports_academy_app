import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/modules/session_form/controllers/session_form_controller.dart';
import 'package:bikelog_strive_app/app/shared_widgets/custom_time_picker.dart';
import 'package:bikelog_strive_app/app/shared_widgets/custom_hour_picker.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class LocationSection extends StatelessWidget {
  LocationSection({super.key});

  final controller = Get.find<SessionFormController>();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Utils.customTextFieldWithLabel(
                controller: controller.locationController,
                context: context,
                title: 'Location',
                isRequired: false,
                hintText: 'Enter Location',
              ),
            ),
            SizedBox(width: 10.w),
            _gpsButton(context),
          ],
        ),
        SizedBox(height: 4.h),
        Obx(() {
          if (controller.locationError.value.isNotEmpty) {
            return Text(
              controller.locationError.value,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.red,
                fontSize: 12.sp,
              ),
            );
          }
          return Text(
            '*No location captured*',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: 10.sp,
              color: AppColors.greyColor,
            ),
          );
        }),
        SizedBox(height: 20.h),
        // Specify meet time toggle
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Specify a meet time?',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: 16.sp,
                color: AppColors.greyColor,
              ),
            ),
            Obx(
              () => Switch(
                value: controller.specifyMeetTime.value,
                onChanged: (value) {
                  controller.specifyMeetTime.value = value;
                },
              ),
            ),
          ],
        ),
        // Meet time picker (show when toggle is ON)
        Obx(() {
          if (controller.specifyMeetTime.value) {
            return Column(
              children: [
                SizedBox(height: 20.h),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Meet at',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontSize: 16.sp,
                        color: AppColors.greyColor,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      '(on the same day as match)',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 10.sp,
                        color: AppColors.greyColor,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    InkWell(
                      onTap: () async {
                        final time = await showDialog<TimeOfDay>(
                          context: context,
                          builder: (BuildContext context) {
                            return CustomTimePicker(
                              initialTime:
                                  controller.meetTime.value ?? TimeOfDay.now(),
                            );
                          },
                        );
                        if (time != null) {
                          controller.meetTime.value = time;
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
                              final time = controller.meetTime.value;
                              String display = 'Select Time';
                              if (time != null) {
                                display = DateFormat('hh:mm a').format(
                                  DateTime(2024, 1, 1, time.hour, time.minute),
                                );
                              }
                              return Text(
                                display,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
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
              ],
            );
          }
          return SizedBox.shrink();
        }),
        SizedBox(height: 20.h),
        // Remind 24 hours before toggle
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Reminder before?',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: 16.sp,
                color: AppColors.greyColor,
              ),
            ),
            Obx(
              () => Switch(
                value: controller.setReminder.value,
                onChanged: (value) {
                  controller.setReminder.value = value;
                },
              ),
            ),
          ],
        ),
        // Reminder hour picker (show when toggle is ON)
        Obx(() {
          if (controller.setReminder.value) {
            return Column(
              children: [
                SizedBox(height: 20.h),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Remind in',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontSize: 16.sp,
                        color: AppColors.greyColor,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    InkWell(
                      onTap: () async {
                        final hours = await showDialog<int>(
                          context: context,
                          builder: (BuildContext context) {
                            return CustomHourPicker(
                              initialHours: controller.reminderDuration.value,
                            );
                          },
                        );
                        if (hours != null) {
                          controller.reminderDuration.value = hours;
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
                              final hours = controller.reminderDuration.value;
                              return Text(
                                '${hours.toString().padLeft(2, '0')} hours',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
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
              ],
            );
          }
          return SizedBox.shrink();
        }),
      ],
    );
  }

  Widget _gpsButton(BuildContext context) {
    return DottedBorder(
      options: RoundedRectDottedBorderOptions(
        dashPattern: [2, 2],
        strokeWidth: 2,
        color: AppColors.strokeColor,
        radius: Radius.circular(8.r),
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 11.5.h),
      ),
      child: Row(
        children: [
          Icon(
            Icons.location_on_outlined,
            size: 20.r,
            color: Colors.black.withAlpha(128),
          ),
          SizedBox(width: 6),
          Text('GPS'),
        ],
      ),
    );
  }
}
