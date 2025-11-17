import 'package:get/get.dart';

import '../controllers/leader_board_modules_controller.dart';

class LeaderBoardModulesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LeaderBoardModulesController>(
      () => LeaderBoardModulesController(),
    );
  }
}
