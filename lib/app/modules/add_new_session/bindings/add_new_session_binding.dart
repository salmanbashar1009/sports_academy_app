import 'package:get/get.dart';

import '../controllers/add_new_session_controller.dart';

class AddNewSessionBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AddNewSessionController>(
      () => AddNewSessionController(),
    );
  }
}
