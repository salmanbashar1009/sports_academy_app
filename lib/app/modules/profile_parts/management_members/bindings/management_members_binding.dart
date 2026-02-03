import 'package:get/get.dart';
import '../controllers/management_members_controller.dart';

class ManagementMembersBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ManagementMembersController>(
      () => ManagementMembersController(),
    );
  }
}
