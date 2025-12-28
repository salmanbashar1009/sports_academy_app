import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/constants/app_icons.dart';
import 'package:bikelog_strive_app/app/core/constants/app_images.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/modules/edit_profile/views/widgets/edit_profile_avatar.dart';
import 'package:bikelog_strive_app/app/modules/profile/controllers/profile_controller.dart';
import 'package:bikelog_strive_app/app/modules/profile/views/widgets/info_tile_column.dart';
import 'package:bikelog_strive_app/app/modules/profile/views/widgets/profile_avatar.dart';
import 'package:bikelog_strive_app/app/modules/profile/views/widgets/profile_button_column.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../models/user_response_by_id.dart';
import 'package:skeletonizer/skeletonizer.dart'; // ← THIS LINE WAS MISSING


class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    // Optional: Trigger data load if not already done
    // controller.getUserById();

    return Scaffold(
      backgroundColor: AppColors.secondaryColor,
      body: Stack(
        children: [
          // Main scrollable content
          SingleChildScrollView(
            child: Column(
              children: [
                // Header background
                Container(
                  width: double.infinity,
                  height: 235.h,
                  decoration: const BoxDecoration(
                    color: AppColors.secondaryColor,
                    image: DecorationImage(
                      image: AssetImage(AppImages.bgCircle),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),

                // Overlapping profile card
                Container(
                  color: Colors.white,
                  child: Transform.translate(
                    offset: Offset(0, -55.h),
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
                          child: Obx(() {
                            final userResponse = controller.userResponse.value;
                            final user = userResponse?.data;

                            // // Loading State → Skeletonizer
                            // if (controller.isLoading.value) {
                            //   return _buildSkeletonLoading();
                            // }

                            // Error or No Data
                            // if (userResponse == null ||
                            //     !userResponse.success ||
                            //     user == null) {
                            //   return _buildErrorState(userResponse?.message);
                            // }

                            // Success → Real User Data
                            return Skeletonizer(
                              justifyMultiLineText: true,
                              enabled: controller.isLoading.value,
                              // containersColor: AppColors.borderColor,
                              effect: ShimmerEffect(
                                baseColor: AppColors.greyColor.withAlpha(100), // Matches typical app theme
                                highlightColor: AppColors.greyColor,
                                duration: const Duration(seconds: 1),
                              ),
                              ignorePointers: true,
                              child: Column(
                                children: [
                                  // Avatar + Name + Role + Email
                                  Transform.translate(
                                    offset: Offset(0, -50.h),
                                    child: Column(
                                      children: [
                                        const ProfileAvatar(), // You can pass user image URL later
                                        SizedBox(height: 12.h),
                                        Text(
                                          user?.role.capitalizeFirst ?? 'User',
                                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        SizedBox(height: 6.h),
                                        Text(
                                          '${user?.firstName} ${user?.lastName}',
                                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.greyColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              
                                  // Info tiles + Buttons
                                  Transform.translate(
                                    offset: Offset(0, -16.h),
                                    child: Column(
                                      children: [
                                        InfoTileColumn(controller: controller,), // You can pass user data here if needed
                                        SizedBox(height: 32.h),
                                        const ProfileButtonColumn(),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: 32.h),
                                ],
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 100.h), // Extra space at bottom
              ],
            ),
          ),

          // Custom AppBar Title
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SizedBox(
              height: 100.h,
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

  // Success: Display real user profile
  // Widget _buildUserProfile(UserResponseByID user, BuildContext context) {
  //   final fullName = '${user.firstName} ${user.lastName?.trim().isNotEmpty == true ? user.lastName : ''}'.trim();
  //
  //   return Column(
  //     children: [
  //       // Avatar + Name + Role + Email
  //       Transform.translate(
  //         offset: Offset(0, -50.h),
  //         child: Column(
  //           children: [
  //             const ProfileAvatar(), // You can pass user image URL later
  //             SizedBox(height: 12.h),
  //             Text(
  //               user.role.capitalizeFirst ?? 'User',
  //               style: Theme.of(context).textTheme.titleMedium?.copyWith(
  //                 fontWeight: FontWeight.w600,
  //               ),
  //             ),
  //             SizedBox(height: 6.h),
  //             Text(
  //               '${user.firstName} ${user.lastName}',
  //               style: Theme.of(context).textTheme.bodyLarge?.copyWith(
  //                 fontWeight: FontWeight.w500,
  //                 color: AppColors.greyColor,
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //
  //       // Info tiles + Buttons
  //       Transform.translate(
  //         offset: Offset(0, -16.h),
  //         child: Column(
  //           children: [
  //              InfoTileColumn(controller: controller,), // You can pass user data here if needed
  //             SizedBox(height: 32.h),
  //             const ProfileButtonColumn(),
  //           ],
  //         ),
  //       ),
  //       SizedBox(height: 32.h),
  //     ],
  //   );
  // }

  // // Loading State with Skeletonizer
  // Widget _buildSkeletonLoading() {
  //   return Skeletonizer(
  //     enabled: true,
  //     effect: ShimmerEffect(
  //       baseColor: Colors.grey[100]!,
  //       highlightColor: Colors.grey[100]!,
  //       duration: const Duration(milliseconds: 1000),
  //     ),
  //     child: Column(
  //       children: [
  //         Transform.translate(
  //           offset: Offset(0, -50.h),
  //           child: Column(
  //             children: [
  //               // Avatar skeleton
  //               Container(
  //                 width: 100.w,
  //                 height: 100.w,
  //                 decoration: const BoxDecoration(
  //                   color: Colors.grey,
  //                   shape: BoxShape.circle,
  //                 ),
  //               ),
  //               SizedBox(height: 12.h),
  //               // Role
  //               Container(width: 100.w, height: 20.h, color: Colors.grey),
  //               SizedBox(height: 8.h),
  //               // Name
  //               Container(width: 180.w, height: 28.h, color: Colors.grey),
  //               SizedBox(height: 8.h),
  //               // Email
  //               Container(width: 220.w, height: 18.h, color: Colors.grey),
  //             ],
  //           ),
  //         ),
  //
  //         Transform.translate(
  //           offset: Offset(0, -16.h),
  //           child: Column(
  //             children: [
  //               // InfoTileColumn skeleton (assuming 4 tiles)
  //               ...List.generate(
  //                 4,
  //                     (_) => Padding(
  //                   padding: EdgeInsets.symmetric(vertical: 12.h),
  //                   child: Row(
  //                     children: [
  //                       Container(width: 50.w, height: 50.w, color: Colors.grey),
  //                       SizedBox(width: 16.w),
  //                       Expanded(
  //                         child: Column(
  //                           crossAxisAlignment: CrossAxisAlignment.start,
  //                           children: [
  //                             Container(width: 80.w, height: 16.h, color: Colors.grey),
  //                             SizedBox(height: 6.h),
  //                             Container(width: 140.w, height: 20.h, color: Colors.grey),
  //                           ],
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //               ),
  //               SizedBox(height: 32.h),
  //
  //               // Button column skeleton (assuming 3 buttons)
  //               ...List.generate(
  //                 3,
  //                     (_) => Padding(
  //                   padding: EdgeInsets.symmetric(vertical: 8.h),
  //                   child: Container(
  //                     width: double.infinity,
  //                     height: 52.h,
  //                     decoration: BoxDecoration(
  //                       color: Colors.grey,
  //                       borderRadius: BorderRadius.circular(12.r),
  //                     ),
  //                   ),
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //         SizedBox(height: 32.h),
  //       ],
  //     ),
  //   );
  // }

  // Error State
  Widget _buildErrorState(String? message) {
    return SizedBox(
      height: 350.h,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 60.sp, color: Colors.redAccent),
            SizedBox(height: 20.h),
            Text(
              message ?? 'Failed to load profile',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16.sp, color: AppColors.greyColor),
            ),
            SizedBox(height: 20.h),
            ElevatedButton.icon(
              onPressed: () => controller.getUserById(),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}