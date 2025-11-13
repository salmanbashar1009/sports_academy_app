import 'package:get/get.dart';

import '../controllers/attendees_details_controller.dart';

class AttendeesDetailsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AttendeesDetailsController>(
      () => AttendeesDetailsController(),
    );
  }
}
