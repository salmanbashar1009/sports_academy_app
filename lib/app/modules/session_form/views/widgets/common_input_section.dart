import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/modules/session_form/controllers/session_form_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';

class CommonInputSection extends StatelessWidget {
  final bool isEditing;

  CommonInputSection({super.key, this.isEditing = false});

  final controller = Get.find<SessionFormController>();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// MEMBER DROPDOWN (Rx)
        Obx(
          () => Utils.customDropdownContainer(
            context: context,
            width: MediaQuery.of(context).size.width * 0.9,
            title: 'Member',
            value: controller.selectedMember.value,
            items: controller.members,
            onChanged: isEditing
                ? (_) {}
                : (value) {
                    controller.selectedMember.value = value!;
                  },
          ),
        ),

        SizedBox(height: 20.h),

        /// SESSION TYPE DROPDOWN
        Obx(
          () => Utils.customDropdownContainer(
            context: context,
            width: MediaQuery.of(context).size.width * 0.9,
            title: 'Session Type',
            value:
                controller.selectedMember.value ==
                    'Strength & Conditioning coach'
                ? controller.strengthSessionType.value
                : controller.selectedSessionType.value,
            items:
                controller.selectedMember.value ==
                    'Strength & Conditioning coach'
                ? controller.gymCategories
                : controller.sessionTypes,
            onChanged: isEditing
                ? (_) {}
                : (value) {
                    if (controller.selectedMember.value ==
                        'Strength & Conditioning coach') {
                      controller.strengthSessionType.value = value!;
                    } else {
                      controller.selectedSessionType.value = value!;
                    }
                  },
          ),
        ),

        SizedBox(height: 20.h),

        /// GYM TYPE DROPDOWN (Only show for GYM sessions)
        Obx(
          () => controller.selectedSessionType.value == 'GYM'
              ? Column(
                  children: [
                    Utils.customDropdownContainer(
                      context: context,
                      width: MediaQuery.of(context).size.width * 0.9,
                      title: 'Gym Type',
                      value: controller.strengthSessionType.value,
                      items: controller.gymCategories,
                      onChanged: isEditing
                          ? (_) {}
                          : (value) {
                              controller.strengthSessionType.value = value!;
                            },
                    ),
                    SizedBox(height: 20.h),
                  ],
                )
              : SizedBox.shrink(),
        ),

        /// CUSTOM GYM TYPE FIELD (show when "Others" is selected and it's GYM session)
        Obx(() {
          if (controller.strengthSessionType.value == 'Others' &&
              controller.selectedSessionType.value == 'GYM') {
            return Column(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Custom Type',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontSize: 16.sp,
                        color: AppColors.greyColor,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Container(
                      height: 46.h,
                      padding: EdgeInsets.symmetric(horizontal: 14.w),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.strokeColor),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: TextField(
                        onChanged: (value) {
                          controller.customGymType.value = value;
                        },
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: 'Enter custom gym type',
                          contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                          hintStyle: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: AppColors.textColor.withAlpha(125),
                              ),
                        ),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20.h),
              ],
            );
          }
          return SizedBox.shrink();
        }),

        /// DATE TIME PICKER
        _buildDateTimePicker(context),

        SizedBox(height: 20.h),
      ],
    );
  }

  /// Date Time Picker Widget
  Widget _buildDateTimePicker(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Date & Time',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontSize: 16.sp,
            color: AppColors.greyColor,
          ),
        ),
        SizedBox(height: 8.h),
        InkWell(
          onTap: () {
            controller.pickDateTime(context);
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
                  final date = controller.selectedDate.value;
                  final time = controller.selectedTime.value;
                  String display = 'Select Date & Time';
                  if (date != null && time != null) {
                    final dt = DateTime(
                      date.year,
                      date.month,
                      date.day,
                      time.hour,
                      time.minute,
                    );
                    display = DateFormat('MM/dd/yyyy hh:mm a').format(dt);
                  }
                  return Text(
                    display,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textColor.withAlpha(125),
                    ),
                  );
                }),
                const Icon(
                  Icons.calendar_today_outlined,
                  color: AppColors.greyColor,
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 4.h),
        Obx(() {
          if (controller.dateTimeError.value.isNotEmpty) {
            return Text(
              controller.dateTimeError.value,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.red,
                fontSize: 12.sp,
              ),
            );
          }
          return SizedBox.shrink();
        }),
      ],
    );
  }
}
