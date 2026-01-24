import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/modules/auth/sign_up/views/widgets/sign_up_input_fields.dart';
import 'package:bikelog_strive_app/app/modules/auth/sign_up/views/widgets/signup_page_header.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';

import '../../../../routes/app_pages.dart';
import '../controllers/sign_up_controller.dart';

class SignUpView extends GetView<SignUpController> {
  SignUpView({super.key});

  @override
  final controller = Get.put(SignUpController());

  @override
  Widget build(BuildContext context) {
    // final storage = StorageService();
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
              SignUpInputFields(controller: controller),
              SizedBox(height: 32.h),
              Obx(
                () => Utils.primaryButton(
                  context: context,
                  title: controller.isLoading.value
                      ? "Please wait..."
                      : controller.selectedRole.value == 'Admin'
                      ? "Subscribe"
                      : "Join Team",
                  backgroundColor: AppColors.tertiaryColor,
                  textColor: AppColors.textColor,
                  isLoading: controller.isLoading, // ← MUST PASS THIS
                  onTap: () {
                    controller.createAccount();
                  },
                ),
              ),
              SizedBox(height: 32.h),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),
                  children: <TextSpan>[
                    TextSpan(text: 'By signing up, you agree to the'),
                    TextSpan(
                      text: ' Terms of Service ',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.secondaryColor,
                          decoration: TextDecoration.underline,
                        decorationColor: AppColors.secondaryColor
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          Get.toNamed(Routes.TERMS_OF_SERVICE);
                        },
                    ),
                    TextSpan(text: 'and '),
                    TextSpan(
                      text: 'privacy policy',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.secondaryColor,
                          decoration: TextDecoration.underline,
                        decorationColor: AppColors.secondaryColor
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          Get.toNamed(Routes.PRIVACY);
                        },
                    ),
                  ],
                ),
              ),
              SizedBox(height: 56.h),
            ],
          ),
        ),
      ),
    );
  }
}
