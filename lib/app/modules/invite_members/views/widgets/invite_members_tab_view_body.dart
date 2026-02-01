import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/invite_members/controllers/invite_members_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/utils/utils.dart';

class InviteMembersTabViewBody extends StatelessWidget {
  InviteMembersTabViewBody({super.key});

  final InviteMembersController controller =
      Get.find<InviteMembersController>();

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => controller.tabBarSelectedIndex.value == 0
          ? _buildAdminTab(context)
          : _buildPlayerTab(context),
    );
  }

  Widget _buildAdminTab(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16.h,
      children: [
        Text(
          'Generate Invite Code',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: Color(0xFF1E546E),
          ),
        ),
        _buildTypeToggle(context),
        _buildCodeDisplay(context),
        Text(
          'Or Send Invite by Email',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: Color(0xFF1E546E),
          ),
        ),
        Utils.customTextFieldWithLabel(
          context: context,
          title: 'Email',
          hintText: 'Enter Email',
          radius: 8.r,
          controller: controller.emailController.value,
        ),
      ],
    );
  }

  Widget _buildPlayerTab(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16.h,
      children: [
        Text(
          'Select Invite Type',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: Color(0xFF1E546E),
          ),
        ),
        _buildTypeToggle(context),
        _buildCodeDisplay(context),
      ],
    );
  }

  Widget _buildTypeToggle(BuildContext context) {
    return Row(
      spacing: 12.w,
      children: [
        _buildTypeButton(context, 'Team'),
        _buildTypeButton(context, 'Parents'),
      ],
    );
  }

  Widget _buildTypeButton(BuildContext context, String type) {
    return Expanded(
      child: GestureDetector(
        onTap: () => controller.selectedInviteType.value = type,
        child: Obx(
          () => Container(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            decoration: BoxDecoration(
              border: Border.all(
                color: controller.selectedInviteType.value == type
                    ? AppColors.secondaryColor
                    : Color(0xFFD1D5DC),
                width: 2,
              ),
              borderRadius: BorderRadius.circular(8.r),
              color: controller.selectedInviteType.value == type
                  ? AppColors.secondaryColor.withOpacity(0.1)
                  : Colors.transparent,
            ),
            child: Center(
              child: Text(
                type,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: controller.selectedInviteType.value == type
                      ? AppColors.secondaryColor
                      : Color(0xFF6B7280),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCodeDisplay(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.secondaryColor.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(12.r),
        color: AppColors.secondaryColor.withOpacity(0.08),
      ),
      child: Column(
        children: [
          Obx(
            () {
              debugPrint('Displaying Invite Code: ${controller.currentInviteCode}');
              return Text(
                controller.currentInviteCode.isEmpty ? 'Waiting for code...' : controller.currentInviteCode,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2,
                ),
              );
            }
          ),
          SizedBox(height: 12.h),
          Row(
            spacing: 10.w,
            children: [
              Expanded(child: _buildCopyButton(context)),
              Expanded(child: _buildShareButton(context)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCopyButton(BuildContext context) {
    return Obx(
      () => GestureDetector(
        onTap: () => controller.copyToClipboard(),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 10.h),
          decoration: BoxDecoration(
            color: controller.codeCopied.value
                ? Colors.green
                : AppColors.secondaryColor,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 6.w,
            children: [
              Icon(
                controller.codeCopied.value ? Icons.check : Icons.copy,
                size: 14.sp,
                color: Colors.white,
              ),
              Text(
                controller.codeCopied.value ? 'Copied!' : 'Copy',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShareButton(BuildContext context) {
    return GestureDetector(
      onTap: () => controller.shareInviteCode(),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.secondaryColor, width: 1.5),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 6.w,
          children: [
            Icon(Icons.share, size: 14.sp, color: AppColors.secondaryColor),
            Text(
              'Share',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.secondaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
