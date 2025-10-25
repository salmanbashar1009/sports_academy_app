import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/app_colors.dart';

class Utils {
  /// custom Text Form Field
  static Widget customTextField({
    required BuildContext context,
    IconData? icon,
    String? hintText,
    TextEditingController? controller,
    Icon? suffixIcon,
    bool? obscureText,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.h, vertical: 2.h),
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.strokeColor),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        spacing: 12.w,
        children: [
          Icon(icon, color: AppColors.greyColor.withAlpha(225)),
          Container(
            height: 12.h, // The desired height of the divider
            width: 1.w, // The thickness of the divider
            color: AppColors.greyColor.withAlpha(225),
          ),
          Expanded(
            child: TextFormField(
              controller: controller,
              obscureText: obscureText ?? false,
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.greyColor.withAlpha(225),
                ),
                suffixIcon: suffixIcon,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// custom elevated button
  static Widget customElevatedButton({
    required BuildContext context,
    Widget? child,
    String? title,
    VoidCallback? onPressed,
    double? radius,
    Color? backgroundColor,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        splashFactory: NoSplash.splashFactory,
        minimumSize: Size(double.infinity, 48.h),
        backgroundColor: backgroundColor ?? AppColors.secondaryColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius ?? 16.r),
        ),
      ),
      child:
          child ??
          Text(
            title ?? ' ',
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(color: AppColors.primaryColor),
          ),
    );
  }

/// primary button
  static Widget primaryButton({
    required BuildContext context,
    VoidCallback? onTap,
    String? title,
    Widget? child,
    double? radius,
    Color? backgroundColor,
    Color? borderColor,
    double? width,
    double? height,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width ?? double.infinity,
        height: height ?? 48.h  ,
        // padding: EdgeInsets.symmetric(vertical: 15.h),
        decoration: BoxDecoration(
          color: backgroundColor ?? AppColors.primaryColor,
          borderRadius: BorderRadius.circular(radius ?? 10.r),
          border: Border.all(color: borderColor ?? AppColors.strokeColor),
        ),
        child:
            child ??
            Text(
              title ?? ' ',
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(color: AppColors.primaryColor),
            ),
      ),
    );
  }
}
