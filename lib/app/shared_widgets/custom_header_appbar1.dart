import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';


class CustomHeaderAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  final String title;
  final String subtitle;
  final String buttonText;
  final VoidCallback? onBackPressed;
  final VoidCallback? onButtonPressed;
  final IconData leadingIcon;
  final IconData buttonIcon;

  const CustomHeaderAppBar({
    super.key,
    required this.title,
    required this.subtitle,
    required this.buttonText,
    this.onBackPressed,
    this.onButtonPressed,
    this.leadingIcon = FontAwesomeIcons.medal,
    this.buttonIcon = Icons.add,
  });

  @override
  Size get preferredSize => Size.fromHeight(90.h);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: const BoxDecoration(
          color: AppColors.primaryColor,
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowColor,
              blurRadius: 4,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            // Left section
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Back button
                  IconButton(
                    onPressed: onBackPressed ?? () => Navigator.pop(context),
                    icon: Icon(
                      Icons.arrow_back,
                      color: AppColors.lightGreyColor,
                      size: 24.sp,
                    ),
                  ),

                  // Circular SVG Icon with gradient border
                  Container(
                    width: 50.w,
                    height: 50.w,
                    padding: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.gradientStart,
                          AppColors.gradientEnd,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.secondaryColor,
                        width: 3.w,
                      ),
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        'assets/images/dashboard/madel.svg',
                        width: 40.w,
                        height: 40.h,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),

                  SizedBox(width: 10.w),

                  // Title and subtitle
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            title,
                            style: TextStyle(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColors.secondaryColor,
                            ),
                          ),
                        ),
                        SizedBox(height: 1.5.h),
                        SizedBox(
                          width: double.infinity,
                          child: Text(
                            subtitle,
                            maxLines: 2,
                            softWrap: true,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.left,
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: AppColors.greyColor,
                              height: 1.1, // better spacing for 2 lines
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(width: 10.w),

            // Right button
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14.r),
                gradient: LinearGradient(
                  colors: [AppColors.gradientStart, AppColors.gradientEnd],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: ElevatedButton.icon(
                onPressed: onButtonPressed,
                icon: Icon(buttonIcon, color: Colors.white, size: 18.sp),
                label: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    buttonText,
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 10.h,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  backgroundColor: AppColors.transparent,
                  shadowColor: AppColors.transparent,
                  minimumSize: Size(60.w, 40.h),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
