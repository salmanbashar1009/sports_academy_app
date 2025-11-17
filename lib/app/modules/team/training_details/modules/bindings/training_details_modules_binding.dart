import 'package:get/get.dart';

import '../controllers/training_details_modules_controller.dart';

class TrainingDetailsModulesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TrainingDetailsModulesController>(
      () => TrainingDetailsModulesController(),
    );
  }
}
