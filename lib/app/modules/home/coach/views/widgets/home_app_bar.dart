import 'package:bikelog_strive_app/app/core/constants/app_icons.dart';
import 'package:bikelog_strive_app/app/modules/profile/controllers/profile_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../routes/app_pages.dart';

class HomeAppBar extends StatelessWidget {
  const HomeAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    final profileController = Get.find<ProfileController>();

    return AppBar(
      elevation: 4,
      shadowColor: Colors.black.withAlpha(30),
      surfaceTintColor: Colors.transparent,
      leadingWidth: 0,
      toolbarHeight: 70.h,
      title: Obx(() {
        final user = profileController.userResponse.value;

        // Get name from API data first, then fall back to storage data
        String displayName = 'User';
        if (user?.data?.firstName != null && user?.data?.lastName != null) {
          displayName = '${user?.data?.firstName} ${user?.data?.lastName}'
              .trim();
        } else if (profileController.storageFirstName.value.isNotEmpty ||
            profileController.storageLastName.value.isNotEmpty) {
          displayName =
              '${profileController.storageFirstName.value} ${profileController.storageLastName.value}'
                  .trim();
        }

        // Get image URL from API data first, then fall back to storage data
        String? imageUrl = user?.data?.imageUrl;
        if ((imageUrl == null || imageUrl.isEmpty) &&
            profileController.storageImageUrl.value.isNotEmpty) {
          imageUrl = profileController.storageImageUrl.value;
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            /// avatar
            GestureDetector(
              onTap: () {
                // Get.toNamed(Routes.profile);
              },
              child: Container(
                height: 40.h,
                width: 40.h,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.primaryColor, width: 2.w),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(25),
                      spreadRadius: 0.5,
                      blurRadius: 3,
                      offset: Offset(1, 2),
                    ),
                  ],
                ),
                child: _buildProfileImage(imageUrl),
              ),
            ),
            SizedBox(width: 8.w),

            /// title and subtitle
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 16.sp,
                      color: Colors.black,
                    ),
                  ),
                  4.verticalSpace,
                  Text(
                    'Team Management Dashboard',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 9.sp,
                      color: Color(0xFF6A7282),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 6.w),

            /// add session button only for coach end
            GestureDetector(
              onTap: () {
                Get.toNamed(Routes.addNewSession);
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 5.h),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFC8A9D8), Color(0xFF6F6F6F)],
                  ),
                  borderRadius: BorderRadius.circular(8.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(25),
                      blurRadius: 4.r,
                      offset: const Offset(1, 2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, color: Color(0xFF7C6EBD), size: 16.r),
                    Text(
                      'Add Session',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 8.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: 4.w),

            GestureDetector(
              onTap: () {
                Get.toNamed(Routes.NOTICE_BOARD_MODULES);
              },
              child: Container(
                width: 38.w,
                height: 38.w,
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: Color(0xFFBBBBBC),
                  borderRadius: BorderRadius.circular(8.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(25),
                      blurRadius: 4.r,
                      offset: const Offset(1, 2),
                    ),
                  ],
                ),
                child: Image.asset(
                  AppIcons.noticeMic,
                ), // notice icon for coach & notification icon for player
              ),
            ),

            SizedBox(width: 4.w),
            //notification
            GestureDetector(
              onTap: () => Get.toNamed('/notification'),
              child: Container(
                width: 50,
                height: 45,
                decoration: BoxDecoration(
                  color: Color(0xFFBABABB),
                  borderRadius: BorderRadius.circular(10.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8.r,
                      offset: Offset(0, 4.h),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.notifications_none,
                  size: 20.r,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildProfileImage(String? imageUrl) {
    if (imageUrl != null && imageUrl.isNotEmpty) {
      return ClipOval(
        clipBehavior: Clip.antiAlias,
        child: Image.network(
          imageUrl,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _buildPersonIcon();
          },
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                    : null,
              ),
            );
          },
        ),
      );
    }

    return _buildPersonIcon();
  }

  Widget _buildPersonIcon() {
    return Container(
      // width: 20,
      // height: 20,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.person, color: Colors.grey.shade600),
    );
  }
}
