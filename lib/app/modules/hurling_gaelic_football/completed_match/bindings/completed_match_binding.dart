import 'package:get/get.dart';

import '../controllers/completed_match_controller.dart';

class CompletedMatchBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CompletedMatchController>(
      () => CompletedMatchController(),
    );
  }
}
