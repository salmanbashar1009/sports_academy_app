import 'package:get/get.dart';

import '../controllers/personal_season_details_modules_controller.dart';

class PersonalSeasonDetailsModulesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PersonalSeasonDetailsModulesController>(
      () => PersonalSeasonDetailsModulesController(),
    );
  }
}
