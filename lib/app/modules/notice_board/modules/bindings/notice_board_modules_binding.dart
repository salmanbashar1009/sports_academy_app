import 'package:get/get.dart';

import '../controllers/notice_board_modules_controller.dart';

class NoticeBoardModulesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<NoticeBoardModulesController>(
      () => NoticeBoardModulesController(),
    );
  }
}
