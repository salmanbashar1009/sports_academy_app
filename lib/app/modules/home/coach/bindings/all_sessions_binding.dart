import 'package:get/get.dart';

import '../controllers/home_controller.dart';

class AllSessionsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(() => Get.find<HomeController>());
  }
}
