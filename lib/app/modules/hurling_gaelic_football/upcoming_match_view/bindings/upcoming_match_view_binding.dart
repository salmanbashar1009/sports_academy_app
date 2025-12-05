import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football/upcoming_match_view/controllers/lineout_controller.dart';
import 'package:get/get.dart';

import '../controllers/instruction_controller.dart';
import '../controllers/upcoming_match_view_controller.dart';

class UpcomingMatchViewBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<UpcomingMatchViewController>(
      () => UpcomingMatchViewController(),
    );
    Get.lazyPut<InstructionsController>(() => InstructionsController());
    Get.lazyPut<LineoutController>(() => LineoutController());
    // ...other controllers...
  }
}
