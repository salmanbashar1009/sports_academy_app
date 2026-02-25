import 'package:get/get.dart';
import '../controllers/edit_team_name_controller.dart';

class EditTeamNameBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EditTeamNameController>(() => EditTeamNameController());
  }
}
