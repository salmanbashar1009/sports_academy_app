import 'package:get/get.dart';

import '../controllers/noticeboard_controller.dart';

class NoticeboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<NoticeboardController>(
      () => NoticeboardController(),
    );
  }
}
