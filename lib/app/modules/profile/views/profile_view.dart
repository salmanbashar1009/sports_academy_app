import 'package:bikelog_strive_app/app/core/constants/app_icons.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/modules/profile/views/widgets/info_tile_column.dart';
import 'package:bikelog_strive_app/app/modules/profile/views/widgets/profile_button_column.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_images.dart';
import 'widgets/profile_avatar.dart';
import '../controllers/profile_controller.dart';

class ProfileView extends GetView<ProfileController> {
   const ProfileView({super.key});

  // final ProfileController controller = Get.put(ProfileController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Utils.buildAppBarTitle(
            context: context,
            title: 'Profile',
            textColor: AppColors.primaryColor,
            backgroundColor: AppColors.secondaryColor,
            iconPath: AppIcons.profileHeaderIcon,
            elevation: 0,
            showBackButton: false,
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  Container(
                    
                    width: double.infinity,
                    height: 160.h,
                    decoration: BoxDecoration(
                      color: AppColors.secondaryColor,
                      image: DecorationImage(
                        image: AssetImage(AppImages.bgCircle),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),

                  Transform.translate(
                    offset: Offset(0, -55.h), // Pull card up into image
                    child: Container(
                      margin: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Card(
                        elevation: 12,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        shadowColor: const Color(0xFF000000).withAlpha(50),
                        color: AppColors.primaryColor,
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                          ),
                          child: Column(
                            children: [
                              /// Avatar + Name
                              Transform.translate(
                                offset: Offset(0, -50.h),
                                child: Column(
                                  children: [
                                    const ProfileAvatar(),
                                    SizedBox(height: 8.h),
                                    Text(
                                      'Coach',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                    Text(
                                      'John Lee',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.greyColor,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              Transform.translate(
                                offset: Offset(0, -16.h),
                                child: Column(
                                  children: [
                                    InfoTileColumn(),
                                    SizedBox(height: 32.h,),
                                    ProfileButtonColumn(),
                                  ],
                                ),
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 32.h.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }


}
