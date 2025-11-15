import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football-upcoming/upcoming_match_view/controllers/instruction_controller.dart';
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football-upcoming/upcoming_match_view/controllers/upcoming_match_view_controller.dart';
import 'package:get/get.dart';
class UpcomingMatchViewBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<UpcomingMatchViewController>(
      () => UpcomingMatchViewController(),
    );
    Get.put(InstructionsController());
  }
}
