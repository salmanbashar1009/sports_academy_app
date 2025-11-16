import 'package:bikelog_strive_app/app/modules/team/personal_season/modules/views/widgets/card.dart';
import 'package:bikelog_strive_app/app/modules/team/personal_season/modules/views/widgets/map_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_icons.dart';
import '../../../../../core/utils/utils.dart';
import '../controllers/personal_season_modules_controller.dart';

class PersonalSeasonModulesView extends GetView<PersonalSeasonModulesController> {
   PersonalSeasonModulesView({super.key});
final PersonalSeasonModulesController controller = Get.put(PersonalSeasonModulesController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Utils.buildAppBarTitle(
            context: context,
            title: 'Personal Sessions',
            textColor: AppColors.secondaryColor,
            backgroundColor: AppColors.primaryColor,
            iconPath: AppIcons.profileHeaderIcon,
            elevation: 0,
          ),
          // Section Title
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "GYM",
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
          ),
          // Main Content
          Expanded(
            child: Obx(() {
              // Show loading indicator
              if (controller.isLoading.value) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              // Show empty state
              if (controller.gymSessions.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.fitness_center,
                        size: 64.sp,
                        color: Colors.grey.shade400,
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        'No gym sessions found',
                        style: TextStyle(
                          fontSize: 16.sp,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                );
              }

              // Show list of sessions
              return RefreshIndicator(
                onRefresh: controller.refreshSessions,
                child: ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  itemCount: controller.gymSessions.length,
                  itemBuilder: (context, index) {
                    final session = controller.gymSessions[index];
                    return Padding(
                      padding: EdgeInsets.only(bottom: 12.h),
                      child: FitnessTestCardWithImages(
                        dateTime: session.dateTime,
                        gymName: session.gymName,
                        statusColor: session.statusColor,
                        locationImage: session.locationImage,
                        gymLocation: session.gymLocation,
                        mapRadius: session.mapRadius,
                        onTap: () {
                          print('Tapped session ID: ${session.id}');
                          controller.navigateToDetails(session.id);
                        },

                      ),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}