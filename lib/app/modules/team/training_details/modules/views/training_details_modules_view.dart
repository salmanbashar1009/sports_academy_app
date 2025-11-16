import 'package:bikelog_strive_app/app/modules/team/training_details/modules/views/widegts/card_upper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_icons.dart';
import '../../../../../core/utils/utils.dart';
import '../../../../session_details/controllers/session_details_controller.dart';
import '../../../../session_details/views/widgets/attendees_section.dart';
import '../../../../session_details/views/widgets/gym_session_info_card.dart';
import '../../../../session_details/views/widgets/match_session_info_card.dart';
import '../../../../session_details/views/widgets/media_section.dart';
import '../../../../session_details/views/widgets/training_recovery_session_info_card.dart';
import '../controllers/training_details_modules_controller.dart';

class TrainingDetailsModulesView
    extends GetView<TrainingDetailsModulesController> {
   TrainingDetailsModulesView({super.key});
final TrainingDetailsModulesController controller = Get.put(TrainingDetailsModulesController());
final SessionDetailsController controller1 = Get.put(SessionDetailsController());


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // AppBar
          Utils.buildAppBarTitle(
            context: context,
            title: 'Training Details',
            textColor: AppColors.secondaryColor,
            backgroundColor: AppColors.primaryColor,
            iconPath: AppIcons.profileHeaderIcon,
            elevation: 0,
          ),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Column(
                children:  [
                  TrainingSessionWidget(
                    date: 'Mon, 12 Aug 2025',
                    time: '07:30 - 09:00',
                    location: 'Falcons Training Center',
                    session: 'Session A',
                    type: 'Indoor',
                  ),
                  SizedBox(height: 20.h),
                  AttendeesSection(controller: controller1),
                  SizedBox(height: 20.h),
                  MediaSection(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
