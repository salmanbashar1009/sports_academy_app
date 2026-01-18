import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/modules/edit_profile/views/widgets/edit_profile_avatar.dart';
import 'package:bikelog_strive_app/app/modules/edit_profile/views/widgets/phone_number_input_field.dart';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';
import '../controllers/edit_profile_controller.dart';

class EditProfileView extends GetView<EditProfileController> {
  EditProfileView({super.key});

  final EditProfileController editProfileController =
      Get.find<EditProfileController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        surfaceTintColor: Colors.transparent,
        leading: Utils.backButton(context: context),
        title: const Text('Edit Profile'),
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
              EditProfileAvatar(),
              SizedBox(height: 10.h),
              Text(
                'Change Profile Picture',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 30.h),
              Utils.customTextFieldWithLabel(
                context: context,
                title: 'First Name',
                textColor: Color(0xFF333333),
                radius: 4.r,
                controller: controller.firstNameController,
              ),
              SizedBox(height: 12.h),
              Utils.customTextFieldWithLabel(
                context: context,
                title: 'Last Name',
                textColor: Color(0xFF333333),
                radius: 4.r,
                controller: controller.lastNameController,
              ),
              SizedBox(height: 12.h),
              Utils.customTextFieldWithLabel(
                context: context,
                title: 'Email',
                textColor: Color(0xFF333333),
                radius: 4.r,
                controller: controller.emailController,
              ),
              SizedBox(height: 12.h),
              PhoneNumberInputField(),
              SizedBox(height: 12.h),
              Utils.customTextFieldWithLabel(
                context: context,
                title: 'Location',
                textColor: Color(0xFF333333),
                radius: 4.r,
                controller: controller.locationController,
              ),
              SizedBox(height: 30.h),
              DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
          
                  border: Border(
                    bottom: BorderSide(color: Color(0xFF1C4E66), width: 2.r),
                  ),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Obx(() => Utils.primaryButton(
                    context: context,
                    backgroundColor: AppColors.secondaryColor,
                    radius: 16.r,
                    title: controller.isLoading.value ? 'Updating...' : 'Update',
                    fontSize: 16.sp,
                    textColor: AppColors.primaryColor,
                    onTap: controller.isLoading.value 
                        ? null 
                        : () {
                            controller.updateProfile();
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
