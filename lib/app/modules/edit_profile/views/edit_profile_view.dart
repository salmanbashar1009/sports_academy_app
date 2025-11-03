import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/modules/edit_profile/views/widgets/phone_number_input_field.dart';
import 'package:bikelog_strive_app/app/modules/profile/views/widgets/profile_avatar.dart';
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
        leading: Utils.backButton(context: context),
        title: const Text('Edit Profile'),
        titleTextStyle: Theme.of(
          context,
        ).textTheme.headlineSmall?.copyWith(color: AppColors.secondaryColor),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: 44.h),
            ProfileAvatar(),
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
              title: 'Name',
              textColor: Color(0xFF333333),
              radius: 4.r,
              controller: controller.nameController,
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
          ],
        ),
      ),
    );
  }
}
