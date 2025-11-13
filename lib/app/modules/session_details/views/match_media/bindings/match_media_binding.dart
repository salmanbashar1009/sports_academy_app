import 'package:get/get.dart';

import '../controllers/match_media_controller.dart';

class MatchMediaBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MatchMediaController>(
      () => MatchMediaController(),
    );
  }
}
