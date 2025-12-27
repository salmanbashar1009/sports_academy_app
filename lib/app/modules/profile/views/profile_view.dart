import 'package:bikelog_strive_app/app/core/constants/app_icons.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/modules/auth/sign_in/controllers/sign_in_controller.dart';
import 'package:bikelog_strive_app/app/modules/auth/sign_in/views/models/login_response.dart';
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


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondaryColor,
      body: Stack(
        children: [
          // Scrollable content (everything except the app bar title)
          SingleChildScrollView(
            child: Column(
              children: [
                // Background header image
                Container(
                  width: double.infinity,
                  height: 235.h,
                  decoration: BoxDecoration(
                    color: AppColors.secondaryColor,
                    image: DecorationImage(
                      image: AssetImage(AppImages.bgCircle),
                      fit: BoxFit.cover,
                    ),

                  ),
                ),

                // The overlapping card
                Container(
                  color: Colors.white,
                  child: Transform.translate(
                    offset: Offset(0, -55.h), // Pull card up over the header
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
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          child: GetBuilder<SignInController>(
                            builder: (signInController){

                              final user = signInController.userData!;

                              return Column(
                                children: [
                                  /// Avatar + Name
                                  Transform.translate(
                                    offset: Offset(0, -50.h),
                                    child: Column(
                                      children: [
                                        const ProfileAvatar(),
                                        SizedBox(height: 8.h),
                                        Text(
                                          user.role ,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          '${user.firstName} ${user.lastName}',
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
                                        SizedBox(height: 32.h),
                                        ProfileButtonColumn(),
                                      ],
                                    ),
                                  ),
                                  // Add extra bottom padding if needed for more content below the card
                                  SizedBox(height: 32.h),
                                ],
                              );
                            },
                          )
                        ),
                      ),
                    ),
                  ),
                ),

                // Additional content below the card (if any) will go here
                SizedBox(height: 100.h), // Example extra space for future content
              ],
            ),
          ),

          // Custom AppBar title overlaid on top
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SizedBox(
              height: 100.h, // Matches the height in your original app bar area
              child: Utils.buildAppBarTitle(
                context: context,
                title: 'Profile',
                spacing: 50,
                textColor: AppColors.primaryColor,
                backgroundColor: AppColors.secondaryColor.withAlpha(50),
                iconPath: AppIcons.profileHeaderIcon,
                showBackButton: false,
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}