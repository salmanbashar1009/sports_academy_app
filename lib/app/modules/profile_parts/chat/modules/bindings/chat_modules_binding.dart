import 'package:get/get.dart';

import '../controllers/chat_modules_controller.dart';

class ChatModulesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ChatModulesController>(
      () => ChatModulesController(),
    );
  }
}
