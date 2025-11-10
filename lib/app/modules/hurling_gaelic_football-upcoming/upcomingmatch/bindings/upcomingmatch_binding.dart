import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football-upcoming/upcomingmatch/controllers/upcomingmatch_controller.dart';
import 'package:get/get.dart';


class UpcomingmatchBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<UpcomingmatchController>(
      () => UpcomingmatchController(),
    );
  }
}
