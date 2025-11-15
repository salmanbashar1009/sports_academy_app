import 'package:get/get.dart';

import '../controllers/team_modules_controller.dart';

class TeamModulesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TeamModulesController>(
      () => TeamModulesController(),
    );
  }
}
