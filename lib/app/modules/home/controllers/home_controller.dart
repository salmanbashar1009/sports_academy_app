import 'package:get/get.dart';

import '../../../data/models/home/session_model.dart';

class HomeController extends GetxController {
  //TODO: Implement HomeController
  var sessions = <Session>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadDummyData();
  }

  void _loadDummyData() {
    sessions.assignAll([
      Session(
        type: "Training",
        dateTime: 'Thu, May 9 \n7:00 AM',
        location: "Main Field",
        coach: "Sarah Johnson",
      ),
      Session(
        type: "Match",
        dateTime: 'Thu, May 9 \n7:00 AM',
        location: "Stadium A",
        coach: "Mike Roberts",
      ),
      Session(
        type: "Match vs Rebels",
        dateTime: 'Thu, May 9 \n7:00 AM',
        location: "Stadium A",
        coach: "Mike Roberts",
        opponent: "Rebels",
      ),
      Session(
        type: "Personal",
        dateTime: 'Thu, May \n9 7:00 AM',
        location: "GymX",
        coach: "Mike Roberts",
      ),
    ]);
  }

  // void editSession(int index) {
  //   // Implement edit logic here
  //
  // }
  //
  // void cancelSession(int index) {
  //   sessions.removeAt(index);
  // }
  //
  // void viewSession(int index) {
  //   // Implement view logic here
  //
  // }
}
