import 'package:get/get.dart';

import '../controllers/archive_season_controller.dart';

class ArchiveSeasonBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ArchiveSeasonController>(
      () => ArchiveSeasonController(),
    );
  }
}
