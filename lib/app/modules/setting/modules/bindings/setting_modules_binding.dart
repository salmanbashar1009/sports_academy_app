import 'package:get/get.dart';

import '../controllers/setting_modules_controller.dart';

class SettingModulesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SettingModulesController>(
      () => SettingModulesController(),
    );
  }
}
