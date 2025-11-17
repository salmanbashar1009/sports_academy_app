import 'package:get/get.dart';

import '../controllers/personal_season_modules_controller.dart';

class PersonalSeasonModulesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PersonalSeasonModulesController>(
      () => PersonalSeasonModulesController(),
    );
  }
}
