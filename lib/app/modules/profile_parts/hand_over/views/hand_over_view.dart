import 'package:bikelog_strive_app/app/modules/profile_parts/hand_over/controllers/hand_over_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/utils.dart';

class HandOverView extends StatelessWidget {
  HandOverView({super.key});

  final HandOverController controller = Get.put(HandOverController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        surfaceTintColor: Colors.transparent,
        leading: Utils.backButton(context: context),
        title: const Text('Hand Over'),
        titleTextStyle: Theme.of(
          context,
        ).textTheme.headlineSmall?.copyWith(color: AppColors.secondaryColor),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: 44.h),
              Utils.customTextFieldWithLabel(
                context: context,
                title: 'Team Name',
                textColor: const Color(0xFF333333),
                radius: 4.r,
                controller: controller.teamNameController,
                hintText: 'Enter team name',
              ),
              SizedBox(height: 12.h),
              Utils.customTextFieldWithLabel(
                context: context,
                title: 'Email',
                textColor: const Color(0xFF333333),
                radius: 4.r,
                controller: controller.emailController,
                hintText: 'Enter email',
              ),
              SizedBox(height: 12.h),
              Obx(() => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Utils.customTextFieldWithLabel(
                        context: context,
                        title: 'Old Password',
                        textColor: const Color(0xFF333333),
                        radius: 4.r,
                        controller: controller.oldPasswordController,
                        hintText: 'Enter old password',
                        obscureText: !controller.isOldPasswordVisible.value,
                        onChanged: (_) => controller.oldPasswordError.value = '',
                        suffixIcon: IconButton(
                          icon: Icon(
                            controller.isOldPasswordVisible.value
                                ? Icons.visibility
                                : Icons.visibility_off,
                            color: Colors.grey,
                          ),
                          onPressed: controller.toggleOldPasswordVisibility,
                        ),
                      ),
                      if (controller.oldPasswordError.value.isNotEmpty)
                        Padding(
                          padding: EdgeInsets.only(top: 4.h, left: 4.w),
                          child: Text(
                            controller.oldPasswordError.value,
                            style: TextStyle(color: Colors.red, fontSize: 12.sp),
                          ),
                        ),
                    ],
                  )),
              SizedBox(height: 12.h),
              Obx(() => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Utils.customTextFieldWithLabel(
                        context: context,
                        title: 'Password',
                        textColor: const Color(0xFF333333),
                        radius: 4.r,
                        controller: controller.passwordController,
                        hintText: 'Enter password',
                        obscureText: !controller.isNewPasswordVisible.value,
                        onChanged: (_) => controller.newPasswordError.value = '',
                        suffixIcon: IconButton(
                          icon: Icon(
                            controller.isNewPasswordVisible.value
                                ? Icons.visibility
                                : Icons.visibility_off,
                            color: Colors.grey,
                          ),
                          onPressed: controller.toggleNewPasswordVisibility,
                        ),
                      ),
                      if (controller.newPasswordError.value.isNotEmpty)
                        Padding(
                          padding: EdgeInsets.only(top: 4.h, left: 4.w),
                          child: Text(
                            controller.newPasswordError.value,
                            style: TextStyle(color: Colors.red, fontSize: 12.sp),
                          ),
                        ),
                    ],
                  )),
              SizedBox(height: 30.h),
              DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: const Color(0xFF1C4E66), width: 2.r),
                  ),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Obx(() => Utils.primaryButton(
                      context: context,
                      backgroundColor: AppColors.secondaryColor,
                      radius: 16.r,
                      title: controller.isLoading.value
                          ? 'Handing Over...'
                          : 'Hand Over',
                      fontSize: 16.sp,
                      textColor: AppColors.primaryColor,
                      onTap: controller.isLoading.value
                          ? null
                          : () {
                              controller.handOver();
                            },
                    )),
              ),
              SizedBox(height: 30.h),
            ],
          ),
        ),
      ),
    );
  }
}
