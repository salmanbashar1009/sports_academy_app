import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/modules/session_form/controllers/session_form_controller.dart';
import 'package:bikelog_strive_app/app/modules/session_form/views/widgets/custom_date_time_picker.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class CommonInputSection extends StatelessWidget {
  CommonInputSection({super.key});

  final controller = Get.find<SessionFormController>();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// MEMBER DROPDOWN (Rx)
        Obx(() => Utils.customDropdownContainer(
              context: context,
              width: MediaQuery.of(context).size.width * 0.9,
              title: 'Member',
              value: controller.selectedMember.value,
              items: controller.members,
              onChanged: (value) {
                controller.selectedMember.value = value!;
              },
            )),

        SizedBox(height: 20.h),

        /// SESSION TYPE DROPDOWN (Rx depends on member)
        Obx(() => Utils.customDropdownContainer(
              context: context,
              width: MediaQuery.of(context).size.width * 0.9,
              title: 'Session Type',
              value: controller.selectedMember.value ==
                      'Strength & Conditioning coach'
                  ? controller.strengthSessionType.value
                  : controller.selectedSessionType.value,
              items: controller.selectedMember.value ==
                      'Strength & Conditioning coach'
                  ? controller.gymCategories
                  : controller.sessionTypes,
              onChanged: (value) {
                if (controller.selectedMember.value ==
                    'Strength & Conditioning coach') {
                  controller.strengthSessionType.value = value!;
                } else {
                  controller.selectedSessionType.value = value!;
                }
              },
            )),

        SizedBox(height: 20.h),

        /// DATE TIME PICKER (no Rx here)
        CustomDateTimePicker(),

        SizedBox(height: 20.h),

      ],
    );
  }
}
