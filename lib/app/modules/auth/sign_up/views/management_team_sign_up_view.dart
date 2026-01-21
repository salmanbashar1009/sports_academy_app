import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controllers/sign_up_controller.dart';
import '../views/widgets/sign_up_input_fields.dart';
import '../views/widgets/signup_page_header.dart';

class ManagementTeamSignUpView extends GetView<SignUpController> {
  ManagementTeamSignUpView({super.key});

  @override
  final controller = Get.put(SignUpController());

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
              SizedBox(height: 24.h),
              Text(
                'Join as Management Team',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'You will need an invitation token to proceed',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
              ),
              SizedBox(height: 24.h),
              SignUpInputFields(controller: controller),
              SizedBox(height: 32.h),
              Obx(
                () => Utils.primaryButton(
                  context: context,
                  title: controller.isLoading.value
                      ? "Please wait..."
                      : "Join Team",
                  backgroundColor: AppColors.tertiaryColor,
                  textColor: AppColors.textColor,
                  isLoading: controller.isLoading,
                  onTap: () {
                    controller.createAccount();
                  },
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
