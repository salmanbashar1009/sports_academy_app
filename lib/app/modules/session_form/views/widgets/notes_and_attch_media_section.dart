import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/utils.dart';
import '../../controllers/session_form_controller.dart';
import 'button_row.dart';
import '../../../../shared_widgets/file_picker_conteiner.dart';

class NotesAndAttchMediaSection extends StatelessWidget {
  NotesAndAttchMediaSection({super.key});

  final controller = Get.find<SessionFormController>();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 20.h),
        Utils.customTextFieldWithLabel(
          controller: controller.notesController,
          context: context,
          title: 'Notes / Instructions',
          hintText: 'Add any additional notes...',
          maxLine: 3,
        ),
        SizedBox(height: 20.h),
        FilePickerContainer(onTap: controller.pickFiles),
        SizedBox(height: 20.h),
        Column(
          spacing: 5.h,
          children: [
            GestureDetector(
              onTap: () {
                controller.postReminderToNoticeBoard.value =
                    !controller.postReminderToNoticeBoard.value;
              },
              child: Row(
                spacing: 3.w,
                children: [
                  Obx(
                    () => Icon(
                      controller.postReminderToNoticeBoard.value
                          ? Icons.check_box_rounded
                          : Icons.check_box_outline_blank_rounded,
                      color: controller.postReminderToNoticeBoard.value
                          ? AppColors.secondaryColor
                          : AppColors.greyColor,
                      size: 15.r,
                    ),
                  ),
                  Text(
                    'Reminder in Noticeboard',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.greyColor,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              'Turn on to auto-post reminder on the noticeboard when saving.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 10.sp,
                color: AppColors.greyColor,
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        ButtonRow(
          lastButtonOnTap: () async {
            await controller.createSession();
          },
        ),
        SizedBox(height: 12.h),
      ],
    );
  }
}
