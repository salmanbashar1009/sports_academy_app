import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/services/api_services/api_service.dart';
import 'package:bikelog_strive_app/app/core/urls/urls.dart';
import 'package:bikelog_strive_app/app/data/models/attendance_model.dart';
import 'package:bikelog_strive_app/app/data/models/calendar_session_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AttendeesDetailsController extends GetxController {
  final ApiService _apiService = ApiService();

  var selectedAttendanceTab = 0.obs;
  final List<String> tabs = ['All', 'Attend', 'Not Attend', 'Pending'];

  var session = Rxn<Session>();
  var isLoading = false.obs;

  var attendingPlayers = <AttendanceModel>[].obs;
  var notAttendingPlayers = <AttendanceModel>[].obs;
  var pendingPlayers = <AttendanceModel>[].obs;
  var allPlayers = <AttendanceModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    // Support both Session object and Map from legacy controllers
    if (Get.arguments is Session) {
      setSession(Get.arguments as Session);
    } else if (Get.arguments is Map<String, dynamic>) {
      setSession(Session.fromJson(Get.arguments as Map<String, dynamic>));
    }
  }

  void setSession(Session newSession) {
    session.value = newSession;
    _filterPlayers();
  }

  void _filterPlayers() {
    final attendance = session.value?.attendance ?? [];
    allPlayers.assignAll(attendance);
    attendingPlayers.assignAll(attendance.where((p) => p.isAttending == true));
    notAttendingPlayers.assignAll(
      attendance.where((p) => p.isAttending == false),
    );
    pendingPlayers.assignAll(attendance.where((p) => p.isAttending == null));
  }

  List<AttendanceModel> get currentPlayers {
    switch (selectedAttendanceTab.value) {
      case 1:
        return attendingPlayers;
      case 2:
        return notAttendingPlayers;
      case 3:
        return pendingPlayers;
      default:
        return allPlayers;
    }
  }

  void changeAttendacneTab(int index) {
    selectedAttendanceTab.value = index;
  }

  Future<void> updatePlayerAttendance(
    String attendanceId,
    bool? isAttending,
    String? reason,
  ) async {
    if (session.value == null) return;

    final sessionId = session.value!.id;

    try {
      isLoading.value = true;

      // PRE-UPDATE LOCAL STATE for snappy UI
      final originalAttendance = List<AttendanceModel>.from(
        session.value!.attendance,
      );

      final updatedAttendance = session.value!.attendance.map((a) {
        if (a.id == attendanceId) {
          return AttendanceModel(
            id: a.id,
            player: a.player,
            isAttending: isAttending,
            absenceReason: reason,
          );
        }
        return a;
      }).toList();

      session.value = Session(
        id: session.value!.id,
        title: session.value!.title,
        type: session.value!.type,
        datetime: session.value!.datetime,
        locationName: session.value!.locationName,
        location: session.value!.location,
        note: session.value!.note,
        media: session.value!.media,
        attendance: updatedAttendance,
      );
      _filterPlayers();

      // API CALL
      final response = await _apiService.patch<Map<String, dynamic>>(
        path: Urls.updateAttendance(sessionId, attendanceId),
        data: {"isAttending": isAttending, "absenceReason": reason ?? ""},
      );

      if (response != null && response['success'] == true) {
        Get.snackbar(
          'Updated',
          'Attendance status updated successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.secondaryColor.withAlpha(200),
          colorText: Colors.white,
        );
      } else {
        // Rollback on failure
        _rollbackAttendance(originalAttendance);
        Get.snackbar(
          'Error',
          'Failed to update attendance on server',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withAlpha(200),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      debugPrint('❌ Error updating player attendance: $e');
      // No rollback here if we want to stay optimistic, but usually better to revert if API definitely failed
      // For now, let's just show error
      Get.snackbar(
        'Error',
        'An error occurred: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withAlpha(200),
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void _rollbackAttendance(List<AttendanceModel> original) {
    if (session.value == null) return;
    session.value = Session(
      id: session.value!.id,
      title: session.value!.title,
      type: session.value!.type,
      datetime: session.value!.datetime,
      locationName: session.value!.locationName,
      location: session.value!.location,
      note: session.value!.note,
      media: session.value!.media,
      attendance: original,
    );
    _filterPlayers();
  }
}
