import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../views/widgets/signup_page_header.dart';

class SignUpRoleSelectionView extends StatelessWidget {
  const SignUpRoleSelectionView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        surfaceTintColor: Colors.transparent,
        leading: Utils.backButton(context: context),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// sign up page header
              SignupPageHeader(),
              SizedBox(height: 32.h),
              Text(
                'Choose Your Role',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Select how you want to use BikeLog Strive',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
              ),
              SizedBox(height: 32.h),

              /// Admin Card
              _RoleCard(
                title: 'Admin/Team Manager',
                description: 'Create and manage a team',
                icon: Icons.admin_panel_settings,
                onTap: () => Get.toNamed(Routes.ADMIN_SIGN_UP),
              ),
              SizedBox(height: 16.h),

              /// Management Team Card
              _RoleCard(
                title: 'Management Team',
                description: 'Join as a team coach or manager',
                icon: Icons.groups,
                onTap: () => Get.toNamed(Routes.MANAGEMENT_TEAM_SIGN_UP),
              ),
              SizedBox(height: 16.h),

              /// Player Card
              _RoleCard(
                title: 'Player',
                description: 'Join a team as a player',
                icon: Icons.sports_soccer,
                onTap: () => Get.toNamed(Routes.PLAYER_SIGN_UP),
              ),
              SizedBox(height: 56.h),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onTap;

  const _RoleCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.tertiaryColor.withOpacity(0.3)),
          borderRadius: BorderRadius.circular(12.r),
        ),
        padding: EdgeInsets.all(16.w),
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                color: AppColors.tertiaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10.r),
              ),
              padding: EdgeInsets.all(12.w),
              child: Icon(icon, color: AppColors.tertiaryColor, size: 28.w),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    description,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: Colors.grey),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.tertiaryColor),
          ],
        ),
      ),
    );
  }
}
