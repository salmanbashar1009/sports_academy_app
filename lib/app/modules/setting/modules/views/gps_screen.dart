

import 'package:bikelog_strive_app/app/modules/setting/modules/views/widgets/frame_with_shadow.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/utils/utils.dart';
import '../../../profile_parts/privacy/views/privacy_view.dart';
import '../controllers/setting_modules_controller.dart';

class GpsScreen extends GetView<SettingModulesController> {
  GpsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Utils.buildAppBarTitle(
            context: context,
            title: 'GPS Requirement',
            textColor: AppColors.secondaryColor,
            backgroundColor: AppColors.primaryColor,
            iconPath: AppIcons.profileHeaderIcon,
          ),

          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding:  EdgeInsets.symmetric(vertical: 30.r),
                child: Column(
                  children: [
                    FrameWithShadow(),
                ]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}