import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/utils/utils.dart';
import '../controllers/setting_modules_controller.dart';

class SettingModulesView extends GetView<SettingModulesController> {
  const SettingModulesView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SettingModulesView'),
        centerTitle: true,
      ),
      body:  Center(
        child: Utils.buildAppBarTitle(
          context: context,
          title: 'Profile',
          textColor: AppColors.primaryColor,
          backgroundColor: AppColors.secondaryColor,
          iconPath: AppIcons.profileHeaderIcon,
          elevation: 0,
        ),
      ),
    );
  }
}
