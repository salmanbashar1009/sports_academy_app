import 'package:get/get.dart';

import '../controllers/match_log_details_modules_controller.dart';

class MatchLogDetailsModulesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MatchLogDetailsModulesController>(
      () => MatchLogDetailsModulesController(),
    );
  }
}
