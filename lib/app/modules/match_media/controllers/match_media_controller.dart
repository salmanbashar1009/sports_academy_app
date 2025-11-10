import 'package:get/get.dart';


class MatchMediaController extends GetxController {
  final RxInt selectedTabIndex = 0.obs;

  final List<String> tabs = ['All', 'Photos', 'Videos'];

  void changeTab(int index) {
    selectedTabIndex.value = index;
    // Add your logic here (fetch data, update UI, etc.)
  }

}


