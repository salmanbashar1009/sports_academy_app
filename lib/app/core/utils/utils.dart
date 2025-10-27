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
    Widget? suffixIcon,
    bool? obscureText,
    ValueChanged<String>? onChanged,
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
              onChanged: onChanged,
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
    Color? textColor,
    double? width,
    double? height,
    double? fontSize,
    LinearGradient? gradient
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        width: width ?? double.infinity,
        height: height ?? 48.h,
        // padding: EdgeInsets.symmetric(vertical: 15.h),
        decoration: BoxDecoration(
          color: backgroundColor ?? AppColors.primaryColor,
          borderRadius: BorderRadius.circular(radius ?? 10.r),
          border: Border.all(color: borderColor ?? AppColors.strokeColor),
          gradient: gradient
        ),
        child:
            child ??
            Text(
              title ?? ' ',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: textColor ?? AppColors.primaryColor,
                fontSize: fontSize ?? 18.sp,
              ),
            ),
      ),
    );
  }

  /// back button
  static Widget backButton({
    required BuildContext context,
    VoidCallback? onTap,
    Color? buttonColor,
  }) {
    return GestureDetector(
      onTap: onTap ?? () => Navigator.pop(context),
      child: Icon(
        Icons.arrow_back,
        color: buttonColor ?? AppColors.textColor,
        size: 24.r,
      ),
    );
  }

  /// custom drop down container

  static Widget customDropdownContainer({
    required BuildContext context,
    required String title,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    // String hintText = 'Select Role',
    Color backgroundColor = Colors.white,
    Color selectedColor = AppColors.secondaryColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: AppColors.greyColor),
        ),
        SizedBox(height: 6.h),
        Container(
          height: 46.h,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(color: AppColors.strokeColor, width: 1.w),
          ),
          child: Theme(
            data: Theme.of(context).copyWith(
              focusColor: AppColors.secondaryColor,
              dropdownMenuTheme: DropdownMenuThemeData(
                menuStyle: MenuStyle(
                  padding: WidgetStateProperty.all(EdgeInsets.zero),
                  elevation: WidgetStateProperty.all(2),
                  shape: WidgetStateProperty.all(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                ),
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                isExpanded: true,
                menuWidth: 150.w,
                padding: EdgeInsets.symmetric(horizontal: 14.w),
                dropdownColor: Colors.white,
                icon: Icon(
                  Icons.keyboard_arrow_down,
                  color: AppColors.greyColor,
                ),
                focusColor: Colors.white,
                borderRadius: BorderRadius.circular(10.r),

                selectedItemBuilder: (BuildContext context) {
                  return items.map((String item) {
                    return Container(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        item,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textColor.withAlpha(125),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    );
                  }).toList();
                },
                items: items.map((String item) {
                  final bool isSelected = item == value;
                  return DropdownMenuItem<String>(
                    value: item,
                    child: Text(
                      item,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: isSelected ? Colors.white : AppColors.textColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: onChanged,
              ),
            ),
          ),
        ),
      ],
    );
  }

  static Widget statCard({
    required String title,
    required String value,
    required IconData icon,
    required BuildContext context,
    required LinearGradient gradient,
    EdgeInsets? margin,
    Color? textColor,
    Color? valueAndIconColor,
  }) {
    return Container(
      margin:margin,
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(fontSize: 10.sp,color:textColor),
              ),
              Text(
                value,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(fontSize: 16.sp,color: valueAndIconColor),
              ),
            ],
          ),
          SizedBox(height: 8),
          Container(
              width: 24.w,
              height: 24.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withAlpha(153),
              ),
              child: Icon(icon, color:valueAndIconColor, size: 16.r)),
        ],
      ),
    );
  }
}
