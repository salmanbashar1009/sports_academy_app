import 'package:get/get.dart';

import '../controllers/instruction_controller.dart';
import '../controllers/lineout_controller.dart';

class UpcomingMatchBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<InstructionsController>(() => InstructionsController());
    Get.lazyPut<LineoutController>(() => LineoutController());
    // ...other controllers...
  }
}
