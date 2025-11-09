import 'package:get/get.dart';

import '../controllers/assign_capabilities_controller.dart';

class AssignCapabilitiesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AssignCapabilitiesController>(
      () => AssignCapabilitiesController(),
    );
  }
}
