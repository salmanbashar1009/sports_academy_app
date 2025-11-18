import 'package:bikelog_strive_app/app/modules/setting/modules/views/widgets/frame_with_shadow.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/utils/utils.dart';
import '../../../profile_parts/privacy/views/privacy_view.dart';
import '../controllers/setting_modules_controller.dart';
import 'gps_screen.dart';

class SettingModulesView extends GetView<SettingModulesController> {
  const SettingModulesView({super.key});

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
            iconPath: AppIcons.profileHeaderIcon,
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
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) =>  GpsScreen()),
                      );
                    },
                  ),

                  buildInfoTile(
                    context: context,
                    title: '🔑  Change Password',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) =>  PrivacyView()),
                      );
                    },
                  ),
                  buildInfoTile(
                    context: context,
                    title: '  Delete account',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) =>  PrivacyView()),
                      );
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
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(fontWeight: FontWeight.w600),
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
