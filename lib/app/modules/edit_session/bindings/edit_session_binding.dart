import 'package:get/get.dart';

import '../controllers/edit_session_controller.dart';

class EditSessionBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EditSessionController>(
      () => EditSessionController(),
    );
  }
}
