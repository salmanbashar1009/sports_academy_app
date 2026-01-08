import 'package:get/get.dart';

import '../controllers/edit_session_controller.dart';
import '../../session_form/controllers/session_form_controller.dart';

class EditSessionBinding extends Bindings {
  @override
  void dependencies() {
    // Create EditSessionController instance
    final editController = EditSessionController();
    
    // Register as EditSessionController
    Get.put<EditSessionController>(editController);
    
    // Also register as SessionFormController so form widgets can find it
    Get.put<SessionFormController>(editController);
  }
}
