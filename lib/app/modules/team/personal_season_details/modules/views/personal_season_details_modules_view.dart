import 'package:bikelog_strive_app/app/modules/team/personal_season_details/modules/views/widgets/all_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_icons.dart';
import '../../../../../core/utils/utils.dart';
import '../../../../session_details/controllers/session_details_controller.dart';
import '../../../../session_details/views/widgets/training_recovery_session_info_card.dart';
import '../controllers/personal_season_details_modules_controller.dart';

class PersonalSeasonDetailsModulesView
    extends GetView<PersonalSeasonDetailsModulesController> {
   PersonalSeasonDetailsModulesView({super.key});
final controller = Get.put(PersonalSeasonDetailsModulesController());
final controller5 = Get.put(SessionDetailsController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // AppBar
          Utils.buildAppBarTitle(
            context: context,
            title: 'Personal Sessions \n Details',
            textColor: AppColors.secondaryColor,
            backgroundColor: AppColors.primaryColor,
            iconPath: AppIcons.profileHeaderIcon,
            elevation: 0,
          ),

          // Section Content
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  seasoinCardwidgetss(),
                  // Add more widgets here if needed
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
