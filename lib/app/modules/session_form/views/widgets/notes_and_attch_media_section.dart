import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/utils.dart';
import '../../controllers/session_form_controller.dart';
import '../../../../shared_widgets/file_picker_conteiner.dart';

class NotesAndAttchMediaSection extends StatelessWidget {
  NotesAndAttchMediaSection({super.key});

  final controller = Get.find<SessionFormController>();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 20.h),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Utils.customTextFieldWithLabel(
              controller: controller.notesController,
              context: context,
              title: 'Notes / Instructions',
              isRequired: false,
              hintText: 'Add any additional notes...',
              maxLine: 3,
            ),
            Obx(
              () => controller.noteError.value.isNotEmpty
                  ? Padding(
                      padding: EdgeInsets.only(top: 6.h, left: 2.w),
                      child: Text(
                        controller.noteError.value,
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    )
                  : SizedBox.shrink(),
            ),
          ],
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
        _buildButtonRow(context),
        SizedBox(height: 12.h),
      ],
    );
  }

  /// Save/Cancel Button Row
  Widget _buildButtonRow(BuildContext context) {
    return Row(
      spacing: 8.w,
      children: [
        Expanded(
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFFE62644), width: 2.r),
              ),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Utils.primaryButton(
              context: context,
              backgroundColor: Color(0xFFE62644).withAlpha(28),
              radius: 8.r,
              title: 'Cancel',
              fontSize: 16.sp,
              textColor: Color(0xFFE62644),
              onTap: () => Get.back(),
            ),
          ),
        ),
        Expanded(
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFF1C4E66), width: 2.r),
              ),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Obx(() {
              return controller.state.isLoading.value
                  ? Center(
                      child: Padding(
                        padding: EdgeInsets.all(12.r),
                        child: SizedBox(
                          height: 20.r,
                          width: 20.r,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.secondaryColor,
                          ),
                        ),
                      ),
                    )
                  : Utils.primaryButton(
                      context: context,
                      backgroundColor: AppColors.secondaryColor,
                      radius: 8.r,
                      title: 'Save Session',
                      textColor: Colors.white,
                      onTap: () async {
                        await controller.submitTrainingSession();
                      },
                    );
            }),
          ),
        ),
      ],
    );
  }
}
