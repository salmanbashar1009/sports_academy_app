import 'package:bikelog_strive_app/app/data/models/attendance_model.dart';
import 'package:bikelog_strive_app/app/data/models/calendar_session_model.dart';
import 'package:get/get.dart';

class AttendeesDetailsController extends GetxController {
  var selectedAttendanceTab = 0.obs;
  final List<String> tabs = ['All', 'Attend', 'Not Attend', 'Pending'];

  var session = Rxn<Session>();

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
}
