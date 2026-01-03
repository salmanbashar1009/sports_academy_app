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
              onTap: firstButtonOnTap ?? () {},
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
            child: Obx(() {
              final controller = Get.find<SessionFormController>();
              return controller.isLoading.value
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
                      backgroundColor: lastBgColor ?? AppColors.secondaryColor,
                      radius: radius ?? 8.r,
                      title: lastButtonTitle ?? 'Save Changes',
                      textColor: lastTitleColor,
                      fontSize: fontSize ?? 16.sp,
                      onTap: lastButtonOnTap ??
                          () {
                            debugPrint(
                              'Save Changes pressed — calling submitTrainingSession()',
                            );
                            controller.submitTrainingSession();
                          },
                    );
            }),
          ),
        ),
      ],
    );
  }
}
