import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/utils.dart';

class ButtonRow extends StatelessWidget {
  const ButtonRow({
    super.key,
  });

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
                bottom: BorderSide(color: Color(0xFFE62644), width: 2.r),
              ),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Utils.primaryButton(
                context: context,
                backgroundColor:Color(0xFFE62644).withAlpha(28),
                radius: 8.r,
                title: 'Cancel',
                fontSize: 16.sp,
                textColor: Color(0xFFE62644),
                onTap: (){
                  // Get.offAllNamed(Routes.signIn);
                }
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
            child: Utils.primaryButton(
                context: context,
                backgroundColor:AppColors.secondaryColor,
                radius: 8.r,
                title: 'Save Changes',
                fontSize: 16.sp,
                onTap: (){
                  // Get.offAllNamed(Routes.signIn);
                }
            ),
          ),
        ),
      ],
    );
  }
}
