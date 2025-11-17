
import 'package:get/get.dart';

import '../controllers/instruction_controller.dart';
import '../controllers/upcoming_match_view_controller.dart';
class UpcomingMatchViewBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<UpcomingMatchViewController>(
      () => UpcomingMatchViewController(),
    );
    Get.put(InstructionsController());
  }
}
