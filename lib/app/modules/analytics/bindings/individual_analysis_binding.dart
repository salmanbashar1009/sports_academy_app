import 'package:get/get.dart';

import '../controllers/individual_analysis_controller.dart';

class IndividualAnalysisBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<IndividualAnalysisController>(
      () => IndividualAnalysisController(),
    );
  }
}
