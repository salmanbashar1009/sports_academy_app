import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';

import '../constants/app_colors.dart';

class Utils {
  /// custom Text Form Field with label,icon and divider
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
        mainAxisAlignment: MainAxisAlignment.start,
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

  /// custom Text Form Field with label
  static Widget customTextFieldWithLabel({
    required BuildContext context,
    String? title,
    String? hintText,
    TextEditingController? controller,
    Widget? suffixIcon,
    bool? obscureText,
    int? maxLine,
    Color? textColor,
    double? radius,
    ValueChanged<String>? onChanged,
    bool? readOnly,
    double? fontSize,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        title != null
            ? Text(
                title,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: textColor ?? AppColors.greyColor,
                ),
              )
            : SizedBox.shrink(),
        SizedBox(height: 2.h),
        Container(
          alignment: Alignment.center,
          padding: EdgeInsets.only(left: 14.h, top: 0, bottom: 5.h),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.strokeColor),
            borderRadius: BorderRadius.circular(radius ?? 10.r),
          ),
          child: TextFormField(
            controller: controller,
            readOnly: readOnly ?? false,
            obscureText: obscureText ?? false,
            style: Theme.of(context).textTheme.bodyMedium,
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.greyColor.withAlpha(200),
                fontSize: fontSize ?? 14.sp
              ),
              suffixIcon: suffixIcon,
            ),
            maxLines: maxLine ?? 1,
          ),
        ),
      ],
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
        elevation: 3,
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
  /// primary button with loading support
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
    LinearGradient? gradient,
    RxBool? isLoading, // ← ADD THIS
  }) {
    return GestureDetector(
      onTap: isLoading != null && isLoading.value ? null : onTap,
      child: Container(
        alignment: Alignment.center,
        width: width ?? double.infinity,
        height: height ?? 48.h,
        decoration: BoxDecoration(
          color: backgroundColor ?? AppColors.primaryColor,
          borderRadius: BorderRadius.circular(radius ?? 10.r),
          border: Border.all(color: borderColor ?? AppColors.strokeColor),
          gradient: gradient,
        ),
        child: isLoading != null && isLoading.value
            ? const CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              )
            : child ??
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
      child: Padding(
        padding: EdgeInsets.only(left: 12.w),
        child: Icon(
          Icons.keyboard_backspace,
          color: buttonColor ?? AppColors.textColor,
          size: 24.r,
        ),
      ),
    );
  }

  static Widget buildAppBarTitle({
    required BuildContext context,
    String? title,
    IconData? icon,
    Color? backgroundColor,
    Color? textColor,
    String? iconPath,
    Widget? child,
    double? elevation,
    String? subTitle,
    Color? iconColor,
    VoidCallback? onTap,
    double? spacing,
    bool showBackButton = true,
  }) {
    return AppBar(
      leading: showBackButton
          ? Utils.backButton(context: context, onTap: onTap)
          : SizedBox.shrink(),
      backgroundColor: backgroundColor ?? AppColors.primaryColor,
      surfaceTintColor: Colors.transparent,
      elevation: elevation ?? 4,
      toolbarHeight: 70.h,
      leadingWidth: 40.w,
      centerTitle: true,
      shadowColor: Color(0xFF000000).withAlpha(55),
      title: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            iconPath != null
                ? Image.asset(iconPath, width: 40.w)
                : icon != null ? Container(
                    width: 40.w,
                    height: 40.h,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xFF2F7FA6).withAlpha(26),
                          Color(0xFF2F7FA6),
                        ],
                      ),
                      shape: BoxShape.circle,
                      border: Border.all(color: Color(0xFF1E546E), width: 2.w),
                    ),
                    child:
                        child ??
                        Icon(
                          icon ,
                          color: Colors.white,
                          size: 20.r,
                        ),
                  ) : SizedBox.shrink(),
            SizedBox(width: 10.w),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: textColor ?? Color(0xFF2F7FA6),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subTitle != null
                      ? Text(
                          subTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                                color: AppColors.secondaryColor,
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w500,
                              ),
                        )
                      : SizedBox.shrink(),
                ],
              ),
            ),
          ],
        ),
      ),
      titleTextStyle: Theme.of(context).textTheme.titleMedium?.copyWith(
        color: textColor ?? Color(0xFF2F7FA6),
        fontWeight: FontWeight.w600,
      ),
    );
  }

  /// custom drop down container
  static Widget customDropdownContainer({
    double? width,
    double? popupWidth,
    double? height,
    required BuildContext context,
    String? title,
    required String? value,
    double? radius,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    String? hintText,
    Color backgroundColor = Colors.white,
    Color selectedColor = AppColors.secondaryColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        title != null
            ? Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: AppColors.greyColor),
              )
            : SizedBox.shrink(),

        Container(
          height: height ?? 46.h,
          width: width ?? double.infinity,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(radius ?? 10.r),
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
                hint: Text(
                  hintText ?? 'Select Role',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textColor.withAlpha(125),
                    fontWeight: FontWeight.w400,
                  ),
                ),
                value: value,
                isExpanded: true,
                // menuWidth: popupWidth ?? 150.w,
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
    IconData? icon,
    required BuildContext context,
    required LinearGradient gradient,
    LinearGradient? circleGradient,
    EdgeInsets? margin,
    Color? textColor,
    Color? valueAndIconColor,
    VoidCallback? onTap,
    bool? isViewButtonVisible = false,
    String? imagePath,
  }) {
    return Container(
      margin: margin,
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(6.r),
        boxShadow: [
          BoxShadow(
            blurRadius: 4.r,
            color: Colors.black.withAlpha(20),
            offset: Offset(0.w, 4.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            mainAxisSize: MainAxisSize.min,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 10.sp,
                      color: textColor,
                    ),
                  ),
                  Text(
                    value,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(color: valueAndIconColor),
                  ),
                ],
              ),
              Spacer(),
              Container(
                width: 24.w,
                height: 24.h,
                padding: EdgeInsets.all(3.r),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withAlpha(153),
                  gradient: circleGradient,
                ),
                child: imagePath != null
                    ? Image.asset(imagePath)
                    : Icon(icon, color: valueAndIconColor, size: 16.r),
              ),
            ],
          ),
          isViewButtonVisible == true
              ? GestureDetector(
                  onTap: onTap ?? () {},
                  child: Text(
                    'View',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w600,
                      color: valueAndIconColor,
                    ),
                  ),
                )
              : SizedBox.shrink(),
        ],
      ),
    );
  }

  static Future<bool?> showSuccessMsg({required String msg}) {
    return Fluttertoast.showToast(
      msg: msg,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.TOP,
      timeInSecForIosWeb: 2,
      backgroundColor: Colors.green,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }

  static Future<bool?> showErrorMsg({required String msg}) {
    return Fluttertoast.showToast(
      msg: msg,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.TOP,
      timeInSecForIosWeb: 2,
      backgroundColor: Colors.red,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }

  /// Validate if a URL is a valid image URL
  /// Returns true if URL is valid, false otherwise
  /// Rejects plain text like "aaaa" that are NOT actual URLs
  static bool isValidImageUrl(String? url) {
    if (url == null || url.isEmpty) {
      return false;
    }

    // Trim whitespace
    final trimmedUrl = url.trim();

    // Reject very short strings that are obviously not URLs
    if (trimmedUrl.length < 5) {
      return false;
    }

    // Reject plain text without URL structure (no protocol, no dots, no slashes)
    if (!trimmedUrl.contains('://') &&
        !trimmedUrl.contains('.') &&
        !trimmedUrl.startsWith('assets/')) {
      return false;
    }

    try {
      // Check if it's a valid HTTP(S) URL
      if (trimmedUrl.startsWith('http://') ||
          trimmedUrl.startsWith('https://')) {
        final uri = Uri.parse(trimmedUrl);

        // Verify it's a valid URI with proper host
        if (uri.host.isEmpty) {
          return false;
        }

        // Additional checks for valid domain structure
        if (!uri.host.contains('.')) {
          return false;
        }

        return true;
      }

      // Allow local asset paths
      if (trimmedUrl.startsWith('assets/')) {
        return true;
      }

      // Reject any other format (like file:///, plain text, etc.)
      return false;
    } catch (e) {
      return false;
    }
  }
}
