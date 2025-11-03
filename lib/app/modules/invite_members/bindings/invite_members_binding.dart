import 'package:get/get.dart';

import '../controllers/invite_members_controller.dart';

class InviteMembersBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<InviteMembersController>(
      () => InviteMembersController(),
    );
  }
}
