import 'package:get/get.dart';

import '../controllers/trainig_log_modules_controller.dart';

class TrainigLogModulesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TrainigLogModulesController>(
      () => TrainigLogModulesController(),
    );
  }
}
