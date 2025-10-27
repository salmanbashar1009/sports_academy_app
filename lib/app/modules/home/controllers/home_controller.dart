import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/home/player_model.dart';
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

  /// Position dropdown controller
  final positionController = TextEditingController();
  final RxString selectedPosition = 'All Positions'.obs;
  final List<String> positions = ['All Positions', 'Forward','Midfielder', 'Defender', 'Goalkeeper'];

  var players = <Player>[
    Player(name: "Emma Wilson", position: "Forward", attendance: 95.0),
    Player(name: "Emma Wilson", position: "Defender", attendance: 25.0),
    Player(name: "Emma Wilson", position: "Goalkeeper", attendance: 95.0),
    Player(name: "Emma Wilson", position: "Defender", attendance: 91.0),
    Player(name: "Emma Wilson", position: "Midfielder", attendance: 95.0),
  ].obs;

  void editPlayer(int index) {
    // Simulate edit action (e.g., navigate to edit screen)
    Get.snackbar("Edit", "Editing ${players[index].name} at index $index");
  }

  void editSession(int index) {
    Get.snackbar("Edit", "Editing ${players[index].name} at index $index");

  }

  void cancelSession(int index) {
    sessions.removeAt(index);
  }

  void viewSession(int index) {
    Get.snackbar("Edit", "Editing ${players[index].name} at index $index");

  }
}
