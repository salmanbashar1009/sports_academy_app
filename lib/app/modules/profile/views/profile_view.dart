import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/constants/app_images.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/modules/profile/controllers/profile_controller.dart';
import 'package:bikelog_strive_app/app/modules/profile/views/widgets/info_tile_column.dart';
import 'package:bikelog_strive_app/app/modules/profile/views/widgets/profile_avatar.dart';
import 'package:bikelog_strive_app/app/modules/profile/views/widgets/profile_button_column.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart'; // ← THIS LINE WAS MISSING

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    // Optional: Trigger data load if not already done
    // controller.getUserById();

    return Scaffold(
      backgroundColor: Colors.white,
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

                            // Success → Real User Data
                            return Skeletonizer(
                              justifyMultiLineText: true,
                              enabled: controller.isLoading.value,
                              // containersColor: AppColors.borderColor,
                              effect: ShimmerEffect(
                                baseColor: AppColors.greyColor.withAlpha(
                                  100,
                                ), // Matches typical app theme
                                highlightColor: AppColors.greyColor,
                                duration: const Duration(seconds: 1),
                              ),
                              ignorePointers: true,
                              child: Column(
                                children: [
                                  // Avatar + Name + Role
                                  Transform.translate(
                                    offset: Offset(0, -50.h),
                                    child: Column(
                                      children: [
                                        // Show image from storage first, then API
                                        ProfileAvatar(
                                          imageUrl:
                                              controller
                                                  .storageImageUrl
                                                  .value
                                                  .isNotEmpty
                                              ? controller.storageImageUrl.value
                                              : user?.imageUrl,
                                        ),
                                        SizedBox(height: 12.h),
                                        // Show name from storage first, then API - only if data exists
                                        if (controller
                                                .storageFirstName
                                                .value
                                                .isNotEmpty ||
                                            controller
                                                .storageLastName
                                                .value
                                                .isNotEmpty ||
                                            user?.firstName != null ||
                                            user?.lastName != null)
                                          Text(
                                            controller
                                                        .storageFirstName
                                                        .value
                                                        .isNotEmpty ||
                                                    controller
                                                        .storageLastName
                                                        .value
                                                        .isNotEmpty
                                                ? '${controller.storageFirstName.value} ${controller.storageLastName.value}'
                                                      .trim()
                                                : '${user?.firstName ?? ''} ${user?.lastName ?? ''}'
                                                      .trim(),
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        SizedBox(height: 6.h),
                                        // Show role from storage first, then API - only if data exists
                                        if (controller
                                                .storageRole
                                                .value
                                                .isNotEmpty ||
                                            user?.role != null)
                                          Text(
                                            controller
                                                    .storageRole
                                                    .value
                                                    .isNotEmpty
                                                ? controller
                                                          .storageRole
                                                          .value
                                                          .capitalizeFirst ??
                                                      controller
                                                          .storageRole
                                                          .value
                                                : (user?.role.capitalizeFirst ??
                                                      ''),
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyLarge
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w500,
                                                  color: AppColors.greyColor,
                                                ),
                                          ),
                                        SizedBox(height: 4.h),
                                        // Show team name from storage first, then API - only if data exists
                                        if (controller
                                                .storageTeamName
                                                .value
                                                .isNotEmpty ||
                                            user?.teamName != null)
                                          Text(
                                            controller
                                                    .storageTeamName
                                                    .value
                                                    .isNotEmpty
                                                ? controller
                                                      .storageTeamName
                                                      .value
                                                : (user?.teamName ?? ''),
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w400,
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
                                        InfoTileColumn(
                                          controller: controller,
                                        ), // You can pass user data here if needed
                                        SizedBox(height: 32.h),
                                        const ProfileButtonColumn(),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 40.h),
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
                // icon: Icons.person,
                showBackButton: false,
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget _buildErrorState(String? message) {
  //   return SizedBox(
  //     height: 350.h,
  //     child: Center(
  //       child: Column(
  //         mainAxisAlignment: MainAxisAlignment.center,
  //         children: [
  //           Icon(Icons.error_outline, size: 60.sp, color: Colors.redAccent),
  //           SizedBox(height: 20.h),
  //           Text(
  //             message ?? 'Failed to load profile',
  //             textAlign: TextAlign.center,
  //             style: TextStyle(fontSize: 16.sp, color: AppColors.greyColor),
  //           ),
  //           SizedBox(height: 20.h),
  //           ElevatedButton.icon(
  //             onPressed: () => controller.getUserById(),
  //             icon: const Icon(Icons.refresh),
  //             label: const Text('Retry'),
  //             style: ElevatedButton.styleFrom(
  //               backgroundColor: AppColors.primaryColor,
  //               foregroundColor: Colors.white,
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }
}
