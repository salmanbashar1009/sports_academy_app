import 'package:get/get.dart';

import '../controllers/team_management_dashboard_controller.dart';

class TeamManagementDashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TeamManagementDashboardController>(
      () => TeamManagementDashboardController(),
    );
  }
}
