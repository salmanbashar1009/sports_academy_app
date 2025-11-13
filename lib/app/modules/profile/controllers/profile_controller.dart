import 'package:get/get.dart';

import '../../../routes/app_pages.dart';

class ProfileController extends GetxController {
  //Implement ProfileController

  final count = 0.obs;

  void increment() => count.value++;

  /// Handles value changes from dropdown and performs navigation if needed
  
  var selectedSport = 'Hurling'.obs;
  final List<String> sports = ['Hurling', 'Rugby', 'Football'];
  
  void navigateToSportsPage(String value) {
    switch(value){
      case 'Hurling':
        Get.toNamed(Routes.MATCH);
      case 'Rugby':
        Get.toNamed(Routes.MATCH);
      case "Football":
        Get.toNamed(Routes.MATCH);
      default:
        Get.toNamed(Routes.MATCH);

    }
  }
}