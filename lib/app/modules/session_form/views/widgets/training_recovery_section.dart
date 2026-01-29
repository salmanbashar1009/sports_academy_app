import 'package:bikelog_strive_app/app/modules/session_form/controllers/session_form_controller.dart';
import 'package:bikelog_strive_app/app/modules/session_form/views/widgets/player_selection_container.dart';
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
            SizedBox(height: 8.h),
            Text(
              'Intensity applies to Training only. For Matches leave blank.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 10.sp,
                color: AppColors.greyColor,
              ),
            ),
            SizedBox(height: 16.h),
            controller.selectedSessionType.value == 'Training'
                ? Obx(
                    () => GestureDetector(
                      onTap: () {
                        controller.repeatSession.value =
                            !controller.repeatSession.value;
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
                  )
                : SizedBox.shrink(),
          ],
        ),
        PlayerSelectionContainer(),
      ],
    );
  }
}
