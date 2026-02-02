import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/utils.dart';

class SessionDetailsButtonRow extends StatelessWidget {
  final bool isPlayerView;

  const SessionDetailsButtonRow({super.key, this.isPlayerView = false});

  @override
  Widget build(BuildContext context) {
    // Hide button row for player view
    if (isPlayerView) {
      return SizedBox.shrink();
    }

    return Row(
      spacing: 8.w,
      children: [
        Expanded(
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.textColor, width: 2.r),
              ),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Utils.primaryButton(
              context: context,
              backgroundColor: Color(0xFFFFD700).withAlpha(25),
              radius: 8.r,
              title: 'Edit',
              fontSize: 16.sp,
              textColor: AppColors.textColor,
              onTap: () {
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
                bottom: BorderSide(color: Color(0xFFE62644), width: 2.r),
              ),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Utils.primaryButton(
              context: context,
              backgroundColor: Color(0xFFE62644).withAlpha(28),
              radius: 8.r,
              title: 'Cancel',
              textColor: Color(0xFFE62644),
              fontSize: 16.sp,
              onTap: () {
                // Get.offAllNamed(Routes.signIn);
              },
            ),
          ),
        ),
      ],
    );
  }
}
