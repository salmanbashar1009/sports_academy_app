import 'package:bikelog_strive_app/app/modules/session_form/controllers/session_form_controller.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/utils.dart';
import 'custom_date_time_picker.dart';

class CommonInputSection extends StatelessWidget {
   CommonInputSection({super.key});

   final controller = Get.find<SessionFormController>();

  @override
  Widget build(BuildContext context) {
    return Obx(()=>Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// session type dropdown
        Utils.customDropdownContainer(
          context: context,
          width: MediaQuery.of(context).size.width * 0.9,
          title: 'Member',
          value: controller.selectedMember.value,
          items: controller.members,
          onChanged: (value) {
            controller.selectedMember.value = value!;
            debugPrint('Selected member: $value');
          },
        ),
        SizedBox(height: 20.h),

        /// session type dropdown
        Utils.customDropdownContainer(
          context: context,
          width: MediaQuery.of(context).size.width * 0.9,
          title: 'Session Type',
          value: controller.selectedMember.value == 'Strength & Conditioning coach' ? controller.strengthSessionType.value : controller.selectedSessionType.value,
          items: controller.selectedMember.value == 'Strength & Conditioning coach' ? controller.gymCategories : controller.sessionTypes,
          onChanged: (value) {
            controller.selectedSessionType.value = value!;
            debugPrint('Selected session type: $value');
          },
        ),
        SizedBox(height: 20.h),

        /// date & time picker
        CustomDateTimePicker(),
        SizedBox(height: 20.h),

        /// location text field & gps picker
        Row(
          spacing: 10.w,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Utils.customTextFieldWithLabel(
                controller: controller.locationController.value,
                context: context,
                title: 'Location',
                hintText: 'Enter Location',
                onChanged: (value) {
                  controller.locationController.value.text = value;
                  debugPrint('Location: $value');
                },
              ),
            ),
            DottedBorder(
              options: RoundedRectDottedBorderOptions(
                dashPattern: [2, 2],
                strokeWidth: 2,
                color: AppColors.strokeColor,
                radius: Radius.circular(8.r),
                padding: EdgeInsets.symmetric(
                  horizontal: 10.w,
                  vertical: 11.5.h,
                ),
              ),
              child: SizedBox(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      color: Color(0xFF0A0A0A).withAlpha(128),
                      size: 20.r,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'GPS',
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(
                        color: Color(0xFF0A0A0A).withAlpha(128),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Text(
          '*No location captured*',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontSize: 10.sp,
            color: AppColors.greyColor,
          ),
        ),
        SizedBox(height: 20.h),
      ],
    ));
  }
}
