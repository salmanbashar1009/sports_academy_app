import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/modules/auth/reset_password/views/widgets/privacy_and_policy_section.dart';
import 'package:bikelog_strive_app/app/modules/auth/reset_password/views/widgets/reset_password_input_fields.dart';
import 'package:bikelog_strive_app/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../sign_up/views/widgets/password_validation_item.dart';
import '../controllers/reset_password_controller.dart';

class ResetPasswordView extends GetView<ResetPasswordController> {
  const ResetPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Utils.backButton(context: context, onTap: () => Get.back()),
        surfaceTintColor: Colors.transparent,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 16.h),
              Text(
                'Create New Password',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              SizedBox(height: 56.h),

              ResetPasswordInputFields(controller: controller),

              /// Validation Checklist
              Obx(
                () => ValidationItem(
                  text: 'Minimum of 8-10 characters',
                  isValid: controller.hasMinLength.value,
                ),
              ),
              SizedBox(height: 12),
              Obx(
                () => ValidationItem(
                  text: 'At least one uppercase letter',
                  isValid: controller.hasUppercase.value,
                ),
              ),
              SizedBox(height: 12),
              Obx(
                () => ValidationItem(
                  text: 'At least one lowercase letter',
                  isValid: controller.hasLowercase.value,
                ),
              ),
              SizedBox(height: 12),
              Obx(
                () => ValidationItem(
                  text: 'At least one number',
                  isValid: controller.hasNumber.value,
                ),
              ),
              SizedBox(height: 12),
              Obx(
                () => ValidationItem(
                  text: 'At least one special character (e.g., !@#\$%^&*)',
                  isValid: controller.hasSpecialChar.value,
                ),
              ),
              SizedBox(height: 20.h),
              Obx(
                () => DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Color(0xFF1C4E66), width: 2.r),
                    ),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Utils.primaryButton(
                    context: context,
                    backgroundColor: AppColors.secondaryColor,
                    radius: 16.r,
                    child: controller.isLoading.value
                        ? SizedBox(
                            height: 20.h,
                            width: 20.w,
                            child: CircularProgressIndicator(
                              color: AppColors.primaryColor,
                              strokeWidth: 2,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Update Password",
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(color: AppColors.primaryColor),
                              ),
                              SizedBox(width: 16.w),
                              Icon(
                                Icons.arrow_forward,
                                color: AppColors.primaryColor,
                              ),
                            ],
                          ),
                    onTap: controller.isLoading.value
                        ? null
                        : () async {
                            debugPrint("🔵 Update Password button clicked");

                            final success = await controller.resetPassword();

                            if (success) {
                              debugPrint(
                                "✅ Password reset successful - Navigating to Sign In",
                              );
                              Get.offAllNamed(Routes.signIn);
                            } else {
                              debugPrint(
                                "❌ Password reset failed - Staying on current screen",
                              );
                            }
                          },
                  ),
                ),
              ),
              SizedBox(height: 32.h),
              PrivacyAndPolicySection(),
            ],
          ),
        ),
      ),
    );
  }
}
