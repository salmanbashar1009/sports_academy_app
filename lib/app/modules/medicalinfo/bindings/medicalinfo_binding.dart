import 'package:get/get.dart';

import '../controllers/medicalinfo_controller.dart';

class MedicalinfoBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MedicalinfoController>(
      () => MedicalinfoController(),
    );
  }
}
