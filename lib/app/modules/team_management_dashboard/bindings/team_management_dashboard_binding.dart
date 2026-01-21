import 'package:bikelog_strive_app/app/modules/calender/calender/controllers/calender_controller.dart';
import 'package:bikelog_strive_app/app/modules/profile/controllers/profile_controller.dart';
import 'package:bikelog_strive_app/app/modules/sports/match/controllers/match_controller.dart';
import 'package:get/get.dart';

import '../controllers/team_management_dashboard_controller.dart';

class TeamManagementDashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TeamManagementDashboardController>(
      () => TeamManagementDashboardController(),
    );

    // Get.lazyPut<CalenderController>(
    //       () => CalenderController(),
    // );

    // Use Get.put instead of lazyPut to initialize ProfileController immediately
    // This ensures user data (name, image) is fetched right away on dashboard load
    Get.put<ProfileController>(
      ProfileController(),
    );
    Get.put<MatchController>(
      MatchController(),
    );
  }
}
