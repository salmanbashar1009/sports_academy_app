import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/utils.dart';
import '../../controllers/setting_modules_controller.dart';


class FrameWithShadow extends GetView<SettingModulesController> {
   FrameWithShadow({Key? key}) : super(key: key);
final SettingModulesController controller = Get.put(SettingModulesController());
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 30),
          clipBehavior: Clip.antiAlias,
          decoration: ShapeDecoration(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              side: BorderSide(
                width: 1,
                color: const Color(0x192A7FA9),
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            shadows: [
              BoxShadow(
                color: Color(0x0C000000),
                blurRadius: 31.30,
                offset: Offset(1, 1),
                spreadRadius: -3,
              ),
              BoxShadow(
                color: Color(0x0C000000),
                blurRadius: 4,
                offset: Offset(0, 4),
                spreadRadius: 0,
              )
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: 16),
              Container(
                width: 330,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 330,
                      child: Text(
                        'Control player session preferences. Toggle GPS requirement for personal sessions.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: const Color(0xFF6C7278),
                          fontSize: 16,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w400,
                          height: 1.25,
                        ),
                      ),
                    ),
                    SizedBox(height: 16),
                    Container(
                      width: 327,
                      height: 78,
                      decoration: ShapeDecoration(
                        color: const Color(0xFFFFD700),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'GPS Tracking Mandatory',
                            style: TextStyle(
                              color: const Color(0xFF222222),
                              fontSize: 16,
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w500,
                              height: 1.25,
                            ),
                          ),
                          Obx(
                                () => Transform.scale(
                              scale: 1.2,
                              child: Switch(
                                value: controller.isGPSMandatory.value,
                                onChanged: controller.toggleGPSMandatory,
                                activeColor: Colors.white,
                                activeTrackColor: const Color(0xFF2F7FA6),
                                inactiveThumbColor: Colors.white,
                                inactiveTrackColor: Colors.grey[400],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16),
                    Utils.primaryButton(
                      context: context,
                      title: 'Save Settings',
                      backgroundColor: AppColors.secondaryColor,
                      height: 48.h,
                      width: 327.h,
                      radius: 16.r,
                      onTap: controller.saveSettings,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16),
              Obx(
                    () => Text(
                  controller.currentStatusText,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 14,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}