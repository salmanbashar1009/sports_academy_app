import 'package:get/get.dart';

import '../controllers/completedmatch_controller.dart';

class CompletedmatchBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CompletedmatchController>(
      () => CompletedmatchController(),
    );
  }
}
