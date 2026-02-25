import 'package:bikelog_strive_app/app/modules/profile/controllers/profile_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../core/constants/app_colors.dart';
// import '../../../../../routes/app_pages.dart'; // Removed to avoid circular dependency

class HomeAppBar extends StatelessWidget {
  const HomeAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    final profileController = Get.find<ProfileController>();

    return AppBar(
      toolbarHeight: 70.h,
      title: Obx(() {
        final user = profileController.userResponse.value;

        String displayName =
            user?.data?.firstName ?? profileController.storageFirstName.value;
        if (displayName.isEmpty) displayName = 'Coach';

        String? imageUrl =
            user?.data?.imageUrl ??
            (profileController.storageImageUrl.value.isNotEmpty
                ? profileController.storageImageUrl.value
                : null);

        final String greeting = _getGreeting();

        return Container(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              /// Profile - Circular
              GestureDetector(
                onTap: () => Get.toNamed('/profile'),
                child: Container(
                  height: 48.h,
                  width: 48.h,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.secondaryColor.withOpacity(0.1),
                      width: 1.5.r,
                    ),
                  ),
                  child: _buildProfileImage(imageUrl),
                ),
              ),
              SizedBox(width: 12.w),

              /// Info Section
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      greeting,
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      displayName.capitalizeFirst ?? displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w700,
                        color: AppColors.textColor,
                        height: 1.1,
                      ),
                    ),
                    Text(
                      'Team Dashboard',
                      style: TextStyle(
                        fontSize: 9.sp,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        color: AppColors.secondaryColor,
                      ),
                    ),
                  ],
                ),
              ),

              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildAppBarAction(
                    onTap: () => Get.toNamed('/notice-board'),
                    icon: Icons.campaign_rounded,
                    color: const Color(0xFFF59E0B),
                  ),
                  SizedBox(width: 6.w),
                  _buildAppBarAction(
                    onTap: () => Get.toNamed('/notification'),
                    icon: Icons.notifications_none_rounded,
                    color: AppColors.secondaryColor,
                  ),
                ],
              ),
            ],
          ),
        );
      }),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning,';
    if (hour < 17) return 'Good Afternoon,';
    return 'Good Evening,';
  }

  Widget _buildAppBarAction({
    required VoidCallback onTap,
    required IconData icon,
    required Color color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(8.r),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 24.r, color: color),
      ),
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
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.person, color: Colors.grey.shade600),
    );
  }
}
