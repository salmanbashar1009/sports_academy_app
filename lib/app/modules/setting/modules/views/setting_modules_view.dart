import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/utils.dart';
import '../../../../routes/app_pages.dart';
import '../controllers/setting_modules_controller.dart';

class SettingModulesView extends GetView<SettingModulesController> {
  SettingModulesView({super.key});

  @override
  final SettingModulesController controller = Get.put(
    SettingModulesController(),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Utils.buildAppBarTitle(
            context: context,
            title: 'Setting',
            textColor: AppColors.secondaryColor,
            backgroundColor: AppColors.primaryColor,
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(16.r),
              child: Column(
                children: [
                  buildInfoTile(
                    context: context,
                    title: '📍 GPS Requirement',
                    onTap: () {
                      Get.toNamed(Routes.GPS_SCREEN);
                    },
                  ),
                  buildInfoTile(
                    context: context,
                    title: '🔑  Change Password',
                    onTap: () {
                      Get.toNamed(Routes.CHANGE_PASSWORD_VIEW);
                    },
                  ),
                  buildInfoTile(
                    context: context,
                    title: '  Delete account',
                    onTap: () {
                      _showDeleteAccountDialog(context);
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    Get.dialog(
      Obx(
        () => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Padding(
            padding: EdgeInsets.all(20.r),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.locationColor,
                  size: 50.r,
                ),
                SizedBox(height: 16.h),
                Text(
                  'Delete Account',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.locationColor,
                  ),
                ),
                SizedBox(height: 12.h),
                Text(
                  'Are you sure you want to delete your account? This action cannot be undone and all your data will be permanently removed.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.greyColor,
                  ),
                ),
                SizedBox(height: 24.h),
                Row(
                  children: [
                    Expanded(
                      child: Utils.primaryButton(
                        context: context,
                        title: 'Cancel',
                        backgroundColor: AppColors.secondaryColor,
                        borderColor: AppColors.secondaryColor,
                        textColor: Colors.white,
                        onTap: () => Get.back(),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Utils.primaryButton(
                        context: context,
                        title: 'Delete',
                        isLoading: controller.isLoading,
                        backgroundColor: AppColors.locationColor,
                        borderColor: AppColors.locationColor,
                        textColor: Colors.white,
                        onTap: () {
                          controller.deleteAccount();
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget buildInfoTile({
  required BuildContext context,
  required String title,
  String? valueText,
  VoidCallback? onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: AppColors.greyColor),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          valueText != null
              ? Text(
                valueText,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w400,
                ),
              )
              : Icon(
                Icons.arrow_forward_ios_outlined,
                size: 14.r,
                color: Colors.black.withAlpha(178),
              ),
        ],
      ),
    ),
  );
}
