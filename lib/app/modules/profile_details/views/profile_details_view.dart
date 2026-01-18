import 'package:bikelog_strive_app/app/modules/profile/controllers/profile_controller.dart';
import 'package:bikelog_strive_app/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_images.dart';
import '../../../core/utils/utils.dart';
import '../../profile/views/widgets/profile_avatar.dart';
import '../controllers/profile_details_controller.dart';

class ProfileDetailsView extends GetView<ProfileDetailsController> {
  ProfileDetailsView({super.key});

  final userController = Get.find<ProfileController>();

  @override
  Widget build(BuildContext context) {
    final user = userController.userResponse.value;
    return Scaffold(
      body: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              height: 220.h,
              decoration: BoxDecoration(
                color: AppColors.secondaryColor,
                image: DecorationImage(
                  image: AssetImage(AppImages.bgCircle),
                  fit: BoxFit.cover,
                ),
              ),
              child: Utils.buildAppBarTitle(
                context: context,
                spacing: 24,
                title: 'Profile Details',
                textColor: AppColors.primaryColor,
                backgroundColor: Colors.transparent,
                iconPath: AppIcons.profileHeaderIcon,
                elevation: 0,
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
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                      children: [
                        /// Avatar + Name
                        Transform.translate(
                          offset: Offset(0, -50.h),
                          child: Column(
                            children: [
                              ProfileAvatar(imageUrl: user?.data?.imageUrl),
                              SizedBox(height: 8.h),
                              Text(
                                user?.data?.role ?? '',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              Text(
                                '${user?.data?.firstName ?? ''} ${user?.data?.lastName ?? ''}'
                                    .trim(),
                                style: Theme.of(context).textTheme.bodyLarge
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
                          child: Utils.primaryButton(
                            context: context,
                            title: 'Edit Profile',
                            backgroundColor: AppColors.secondaryColor,
                            height: 34.h,
                            width: 105.h,
                            onTap: () {
                              Get.toNamed(Routes.editProfile);
                            },
                          ),
                        ),
                        _buildInfoTile(
                          context: context,
                          icon: Icons.person,
                          text:
                              '${user?.data?.firstName ?? ''} ${user?.data?.lastName ?? ''}'
                                  .trim()
                                  .isEmpty
                              ? 'No name provided'
                              : '${user?.data?.firstName ?? ''} ${user?.data?.lastName ?? ''.trim()}',
                        ),
                        _buildDivider(),
                        _buildInfoTile(
                          context: context,
                          icon: Icons.email,
                          text: user?.data?.email ?? 'No email provided',
                        ),
                        _buildDivider(),
                        _buildInfoTile(
                          context: context,
                          icon: Icons.phone,
                          text: user?.data?.phone != null
                              ? '${user?.data?.phone!['code'] ?? '+1'}${user?.data?.phone!['number'] ?? 'No phone'}'
                              : 'No phone provided',
                        ),
                        _buildDivider(),
                        _buildInfoTile(
                          context: context,
                          icon: Icons.location_on,
                          text: user?.data?.location ?? 'No location provided',
                        ),
                        SizedBox(height: 60.h),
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
    );
  }

  Widget _buildInfoTile({
    required BuildContext context,
    required IconData icon,
    required String text,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Row(
        children: [
          Icon(icon, color: Color(0xFF1E546E), size: 24.r),
          SizedBox(width: 16.h),
          Text(
            text,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(height: 1, thickness: 1, color: Color(0xFFBFBFBF));
  }
}
