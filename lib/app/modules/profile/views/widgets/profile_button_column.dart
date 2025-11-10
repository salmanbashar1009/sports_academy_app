import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/utils.dart';
import '../../../../routes/app_pages.dart';

class ProfileButtonColumn extends StatelessWidget {
  const ProfileButtonColumn({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 16.w,
      children: [
        DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(

            border: Border(
              bottom: BorderSide(color: Color(0xFF1C4E66), width: 2.r),
            ),
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Utils.primaryButton(
              context: context,
              backgroundColor:AppColors.secondaryColor,
              radius: 16.r,
              title: 'Edit Account',
              fontSize: 16.sp,
              textColor: AppColors.primaryColor,
              onTap: (){
                Get.toNamed(Routes.profileDetails);
              }
          ),
        ),
        Utils.primaryButton(
            context: context,
            backgroundColor:AppColors.tertiaryColor,
            radius: 16.r,
            title: 'Invite Members',
            textColor: AppColors.textColor,
            fontSize: 16.sp,
            onTap: (){
              Get.offAllNamed(Routes.inviteMembers);
            }
        ),
        Utils.primaryButton(
            context: context,
            backgroundColor:AppColors.primaryColor,
            radius: 16.r,
            title: 'Archive Season ',
            textColor: Color(0xFFDB8B03),
            borderColor:  Color(0xFFDB8B03),
            fontSize: 16.sp,
            onTap: (){
               Get.offAllNamed(Routes.ARCHIVE_SEASON);
            }
        ),
      ],
    );
  }
}
