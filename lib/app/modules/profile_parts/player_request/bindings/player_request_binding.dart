import 'package:get/get.dart';
import '../controllers/player_request_controller.dart';

class PlayerRequestBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PlayerRequestController>(
          () => PlayerRequestController(),
    );
  }
}