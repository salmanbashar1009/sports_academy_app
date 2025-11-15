import 'package:get/get.dart';

class CompletedMatchController extends GetxController {
  var selectedTabIndex = 0.obs; // ✅ RxInt

  final count = 0.obs;

  void increment() => count.value++;

  final List<String> sPlayers = [
    "Jhon", "Max", "Messi", "Ronaldo"
  ];

  var selectedPlayer = Rx<String?>(null);
}
