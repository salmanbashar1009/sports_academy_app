import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/constants/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';

import '../../../../shared_widgets/gradint_button.dart';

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
    return AppBar(
      toolbarHeight: 65.h,
      leadingWidth: 5,
      // Main background
      backgroundColor: AppColors.primaryColor,
      surfaceTintColor: Colors.transparent,
      elevation: 2,
      shadowColor: AppColors.strokeColor.withAlpha(100),


      // Padding around content
      titleSpacing: 0,
      // automaticallyImplyLeading:true,

      // Main content layout
      title: Padding(
        padding: EdgeInsets.only(left: 10.w,right: 10.w),
        child: Row(
          children: [

            // SizedBox(width: 8.w),
            GestureDetector(
              onTap: (){
                Get.back();
              },
              child:Icon(FontAwesomeIcons.arrowLeft,color: AppColors.textColor,size: 20.r,),
            ),
            12.horizontalSpace,

            // Circular icon with gradient border
            Container(
              width: 50.w,
              height: 50.w,
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.secondaryColor,width: 2),
                gradient: LinearGradient(
                  colors: [
                    Color(0xFFD4EDDA),
                    Color(0xFFA8D5B0),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                shape: BoxShape.circle,
              ),
              child: Image.asset(AppIcons.matchIcon),
            ),

            SizedBox(width: 10.w),

            // Title + subtitle column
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
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: AppColors.greyColor,
                      height: 1.1,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 12.w),

            // Action button (right side)
            // GradientButton(
            //   buttonText: buttonText,
            //   buttonIcon: buttonIcon,
            //   onButtonPressed: onButtonPressed ?? () {},
            //   gradientStart: AppColors.gradientStart,
            //   gradientEnd: AppColors.gradientEnd,
            // ),
          ],
        ),
      ),

      // Bottom spacing simulation (like your original vertical margin)
      // bottom: PreferredSize(
      //   preferredSize: Size.fromHeight(0.h),
      //   child: SizedBox(height: 0.h),
      // ),
    );
  }
}