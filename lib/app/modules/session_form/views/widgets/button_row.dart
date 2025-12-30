import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';
import '../../controllers/session_form_controller.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/utils.dart';

class ButtonRow extends StatelessWidget {
  const ButtonRow({
    super.key,
    this.firstButtonTitle,
    this.lastButtonTitle,
    this.firstTitleColor,
    this.lastTitleColor,
    this.firstBgColor,
    this.lastBgColor,
    this.firstButtonOnTap,
    this.fontSize,
    this.lastButtonOnTap,
    this.firstButtonBottomColor,
    this.lastButtonBottomColor,
    this.radius,
  });

  final String? firstButtonTitle;
  final String? lastButtonTitle;
  final Color? firstTitleColor;
  final Color? lastTitleColor;
  final Color? firstBgColor;
  final Color? lastBgColor;
  final VoidCallback? firstButtonOnTap;
  final VoidCallback? lastButtonOnTap;
  final Color? firstButtonBottomColor;
  final Color? lastButtonBottomColor;
  final double? fontSize;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8.w,
      children: [
        Expanded(
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: firstButtonBottomColor ?? Color(0xFFE62644),
                  width: 2.r,
                ),
              ),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Utils.primaryButton(
              context: context,
              backgroundColor: firstBgColor ?? Color(0xFFE62644).withAlpha(28),
              radius: radius ?? 8.r,
              title: firstButtonTitle ?? 'Cancel',
              fontSize: fontSize ?? 16.sp,
              textColor: firstTitleColor ?? Color(0xFFE62644),
              onTap:
                  firstButtonOnTap ??
                  () {
                    // Get.offAllNamed(Routes.signIn);
                  },
            ),
          ),
        ),
        Expanded(
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: lastButtonBottomColor ?? Color(0xFF1C4E66),
                  width: 2.r,
                ),
              ),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Utils.primaryButton(
              context: context,
              backgroundColor: lastBgColor ?? AppColors.secondaryColor,
              radius: radius ?? 8.r,
              title: lastButtonTitle ?? 'Save Changes',
              textColor: lastTitleColor,
              fontSize: fontSize ?? 16.sp,
              onTap:
                  lastButtonOnTap ??
                  () {
                    // Print all form values from the controller
                    final controller = Get.find<SessionFormController>();
                    debugPrint('Save Changes pressed');
                    debugPrint(
                      'Selected Member: \\${controller.selectedMember.value}',
                    );
                    debugPrint(
                      'Selected Session Type: \\${controller.selectedSessionType.value}',
                    );
                    debugPrint(
                      'Strength Session Type: \\${controller.strengthSessionType.value}',
                    );
                    debugPrint(
                      'Location: \\${controller.locationController.value.text}',
                    );
                    debugPrint(
                      'Notes: \\${controller.notesController.value.text}',
                    );
                    debugPrint(
                      'Selected Competition: \\${controller.selectedCompetition.value}',
                    );
                    // Print selected date and time together
                    final date = controller.selectedDate.value;
                    final time = controller.selectedTime.value;
                    if (date != null && time != null) {
                      final dt = DateTime(
                        date.year,
                        date.month,
                        date.day,
                        time.hour,
                        time.minute,
                      );
                      debugPrint('Selected Date & Time: \\${dt.toString()}');
                    } else {
                      debugPrint('Selected Date & Time: Not set');
                    }
                  },
            ),
          ),
        ),
      ],
    );
  }
}
