import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football-upcoming/match/controllers/match_controller.dart';
import 'package:get/get.dart';


class MatchBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MatchController>(
      () => MatchController(),
    );
  }
}
