
import 'package:bikelog_strive_app/app/data/models/add_new_session/upcoming_session_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../session_form/controllers/session_form_controller.dart';

class AddNewSessionController extends SessionFormController {
  var sessions = <UpcomingSession>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadSessions();
  }


  void loadSessions() {
    sessions.value = [
      UpcomingSession(
        id: '1',
        type: 'Training',
        repeatInfo: 'Repeats Weekly',
        dateTime: DateTime(2025, 10, 5, 18, 0),
        location: 'Main Training Ground',
        intensity: 'High',
        description: 'Focus on passing drills and tactical formations',
        typeColor: Color(0xFFDBEAFE),
      ),
      UpcomingSession(
        id: '2',
        type: 'Match',
        dateTime: DateTime(2025, 10, 8, 15, 0),
        location: 'Stadium A',
        competition: 'League',
        opponent: 'City FC',
        description: 'Important coach match against top rivals',
        typeColor:Color(0xFFDCFCE7),
      ),
    ];
  }

  void editSession(String id) {
    Get.snackbar(
      'Edit Session',
      'Editing session: $id',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.blue.shade100,
      duration: const Duration(seconds: 2),
    );
  }

  void deleteSession(String id) {
    Get.defaultDialog(
      title: 'Delete Session',
      middleText: 'Are you sure you want to delete this session?',
      textConfirm: 'Delete',
      textCancel: 'Cancel',
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      cancelTextColor: Colors.grey.shade700,
      onConfirm: () {
        sessions.removeWhere((session) => session.id == id);
        Get.back();
        Get.snackbar(
          'Deleted',
          'Session has been deleted',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade100,
          duration: const Duration(seconds: 2),
        );
      },
    );
  }


  /// file picker method




}
