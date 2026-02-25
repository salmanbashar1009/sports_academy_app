import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../controllers/edit_team_name_controller.dart';

class EditTeamNameView extends GetView<EditTeamNameController> {
  const EditTeamNameView({super.key});

  @override
  Widget build(BuildContext context) {
    // Optionally pre-fill if we passed data
    final String currentName = Get.arguments ?? '';
    if (currentName.isNotEmpty && controller.teamNameController.text.isEmpty) {
      controller.setInitialTeamName(currentName);
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        surfaceTintColor: Colors.transparent,
        backgroundColor: Colors.white,
        leading: Utils.backButton(context: context),
        title: const Text('Edit Team Name'),
        titleTextStyle: Theme.of(context).textTheme.titleLarge?.copyWith(
          color: AppColors.secondaryColor,
          fontWeight: FontWeight.bold,
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.all(24.r),
        child: Column(
          children: [
            SizedBox(height: 20.h),
            Utils.customTextFieldWithLabel(
              context: context,
              title: 'Team Name',
              hintText: 'Enter team name',
              controller: controller.teamNameController,
              textColor: AppColors.secondaryColor,
              radius: 12.r,
            ),
            const Spacer(),
            Obx(
              () => Utils.primaryButton(
                context: context,
                title: controller.isLoading.value
                    ? 'Updating...'
                    : 'Update Team Name',
                onTap: controller.isLoading.value
                    ? null
                    : () => controller.updateTeamName(),
                backgroundColor: AppColors.secondaryColor,
                radius: 12.r,
              ),
            ),
            SizedBox(height: 40.h),
          ],
        ),
      ),
    );
  }
}
