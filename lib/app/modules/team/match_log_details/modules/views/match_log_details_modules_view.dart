import 'package:bikelog_strive_app/app/modules/team/match_log_details/modules/views/widgets/custom_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_icons.dart';
import '../../../../../core/utils/utils.dart';
import '../../../../session_details/controllers/session_details_controller.dart';
import '../../../../session_details/views/widgets/attendees_section.dart';
import '../../../../session_details/views/widgets/media_section.dart';
import '../../../training_details/modules/views/widegts/card_upper.dart';
import '../controllers/match_log_details_modules_controller.dart';

class MatchLogDetailsModulesView
    extends GetView<MatchLogDetailsModulesController> {
   MatchLogDetailsModulesView({super.key});
   final SessionDetailsController controller2 = Get.put(SessionDetailsController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
            Utils.buildAppBarTitle(
            context: context,
            title: 'Match Details',
            textColor: AppColors.secondaryColor,
            backgroundColor: AppColors.primaryColor,
            iconPath: AppIcons.profileHeaderIcon,
            elevation: 0,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Column(
                children:  [
                  MatchCardWidget(
                    homeTeam: 'Blue Hawks',
                    awayTeam: 'Red City',
                    homeScore: 2,
                    awayScore: 1,
                    date: 'Sun, Jun 22, 2025',
                    kickOffTime: '18:30',
                    stadium: 'Riverside Arena',
                    matchResult: 'Win',
                    backgroundColor: Color(0xFFFFF4E6),
                  ),

                  SizedBox(height: 20.h),
                  AttendeesSection(controller: controller2),
                  SizedBox(height: 20.h),
                  Utils.customTextFieldWithLabel(
                      context: context,
                      title: 'Notes/Instruction',
                      textColor: AppColors.textColor,
                      maxLine: 4,
                      hintText: 'No Attachments yet...',
                      radius: 6.r
                  ),
                  SizedBox(height: 20.h),
                  MediaSection(),
                  SizedBox(height: 20.h),
                ],
              ),
            ),
          ),

        ],
      ),
    );
  }
}
