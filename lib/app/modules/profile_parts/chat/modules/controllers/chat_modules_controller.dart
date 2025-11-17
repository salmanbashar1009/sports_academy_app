import 'package:get/get.dart';

class ChatModulesController extends GetxController {
  RxInt selectedIndex = 0.obs;

  final List<String> tabs = [
    "All",
    "Team",
    "Management",
    "Direct",
  ];
}
