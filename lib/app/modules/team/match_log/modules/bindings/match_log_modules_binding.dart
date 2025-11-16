import 'package:get/get.dart';

import '../controllers/match_log_modules_controller.dart';

class MatchLogModulesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MatchLogModulesController>(
      () => MatchLogModulesController(),
    );
  }
}
