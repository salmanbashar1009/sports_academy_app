import 'package:get/get.dart';
import '../controllers/session_details_controller.dart';

class PlayerSessionDetailsBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(SessionDetailsController());
  }
}
