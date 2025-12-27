import 'package:bikelog_strive_app/app/modules/profile/controllers/profile_controller.dart';
import 'package:get/get.dart';

import '../controllers/team_management_dashboard_controller.dart';

class TeamManagementDashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TeamManagementDashboardController>(
      () => TeamManagementDashboardController(),
    );
    Get.lazyPut<ProfileController>(
      () => ProfileController(),
    );
  }
}
