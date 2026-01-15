import 'package:get/get.dart';

import '../controllers/player_controller.dart';
import '../controllers/session_details_controller.dart';

class PlayerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PlayerController>(() => PlayerController());
    Get.put<SessionDetailsController>(SessionDetailsController());
  }
}
