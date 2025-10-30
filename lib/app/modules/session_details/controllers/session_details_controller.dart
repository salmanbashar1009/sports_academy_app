import 'package:get/get.dart';

import '../../../data/models/session_details/attendee_model.dart';

class SessionDetailsController extends GetxController {
  //TODO: Implement SessionPageController
  final attendees = <Attendee>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadAttendees();
  }

  void loadAttendees() {
    attendees.value = [
      Attendee(
        name: 'A. Smith',
        imageUrl: 'https://i.pravatar.cc/150?img=1',
        status: AttendeeStatus.confirmed,
      ),
      Attendee(
        name: 'J. Lee',
        imageUrl: 'https://i.pravatar.cc/150?img=12',
        status: AttendeeStatus.confirmed,
      ),
      Attendee(
        name: 'M. Khan',
        imageUrl: 'https://i.pravatar.cc/150?img=13',
        status: AttendeeStatus.confirmed,
      ),
      Attendee(
        name: 'S. Chen',
        imageUrl: 'https://i.pravatar.cc/150?img=5',
        status: AttendeeStatus.confirmed,
      ),
      Attendee(
        name: 'S. Chen',
        imageUrl: 'https://i.pravatar.cc/150?img=9',
        status: AttendeeStatus.pending,
      ),
      Attendee(
        name: 'A. Smith',
        imageUrl: 'https://i.pravatar.cc/150?img=10',
        status: AttendeeStatus.pending,
      ),
      Attendee(
        name: 'A. Smith',
        imageUrl: 'https://i.pravatar.cc/150?img=2',
        status: AttendeeStatus.declined,
      ),
      Attendee(
        name: 'A. Smith',
        imageUrl: 'https://i.pravatar.cc/150?img=16',
        status: AttendeeStatus.declined,
      ),
    ];
  }

  void viewAllAttendees() {
    Get.snackbar(
      'View All',
      'Showing all attendees',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }

  int get confirmedCount =>
      attendees.where((a) => a.status == AttendeeStatus.confirmed).length;

  int get pendingCount =>
      attendees.where((a) => a.status == AttendeeStatus.pending).length;

  int get declinedCount =>
      attendees.where((a) => a.status == AttendeeStatus.declined).length;
}
