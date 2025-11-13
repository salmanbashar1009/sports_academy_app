import 'package:get/get.dart';

class EventDetailsController extends GetxController {
  // Observable variables
  final eventTitle = ''.obs;
  final eventDate = ''.obs;
  final eventTime = ''.obs;
  final eventLocation = ''.obs;
  final matchNotes = ''.obs;

  // Attendance list
  final attendanceList = <AttendanceModel>[].obs;

  // Loading state
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Initialize with dummy data - replace with actual API call
    loadEventDetails();
  }

  // Load event details
  void loadEventDetails() {
    isLoading.value = true;

    // Dummy data - replace with your API call
    eventTitle.value = 'Evening Training';
    eventDate.value = '2025-10-05';
    eventTime.value = '19:00';
    eventLocation.value = 'Community Pitch';
    matchNotes.value = 'Tactical session: pressing + small-sided games...';

    // Load attendance list
    attendanceList.value = [
      AttendanceModel(
        id: '1',
        name: 'Alice Johnson',
        initials: 'AJ',
        status: AttendanceStatus.attending,
        note: null,
      ),
      AttendanceModel(
        id: '2',
        name: 'Bob Smith',
        initials: 'BS',
        status: AttendanceStatus.attending,
        note: null,
      ),
      AttendanceModel(
        id: '3',
        name: 'Charlie Davis',
        initials: 'CD',
        status: AttendanceStatus.notAttending,
        note: 'vacation',
      ),
      AttendanceModel(
        id: '4',
        name: 'David Wilson',
        initials: 'DW',
        status: AttendanceStatus.pending,
        note: null,
      ),
    ];

    isLoading.value = false;
  }

  // Update attendance status
  void updateAttendanceStatus(String id, AttendanceStatus newStatus) {
    final index = attendanceList.indexWhere((item) => item.id == id);
    if (index != -1) {
      attendanceList[index].status = newStatus;
      attendanceList.refresh();

      // TODO: Call API to update status on backend
      // await apiService.updateAttendance(id, newStatus);
    }
  }

  // Add note to attendance
  void updateAttendanceNote(String id, String note) {
    final index = attendanceList.indexWhere((item) => item.id == id);
    if (index != -1) {
      attendanceList[index].note = note;
      attendanceList.refresh();

      // TODO: Call API to update note on backend
    }
  }

  // Update match notes
  void updateMatchNotes(String notes) {
    matchNotes.value = notes;

    // TODO: Call API to save notes
    // await apiService.updateMatchNotes(eventId, notes);
  }

  // Get attendance count by status
  int getAttendanceCount(AttendanceStatus status) {
    return attendanceList.where((item) => item.status == status).length;
  }

  // Get total attendance
  int get totalAttendance => attendanceList.length;

  // Get attending percentage
  double get attendingPercentage {
    if (totalAttendance == 0) return 0;
    return (getAttendanceCount(AttendanceStatus.attending) / totalAttendance) * 100;
  }
}

// Attendance Model
class AttendanceModel {
  final String id;
  final String name;
  final String initials;
  AttendanceStatus status;
  String? note;

  AttendanceModel({
    required this.id,
    required this.name,
    required this.initials,
    required this.status,
    this.note,
  });

  // Convert to JSON for API calls
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'initials': initials,
      'status': status.toString().split('.').last,
      'note': note,
    };
  }

  // Create from JSON
  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    return AttendanceModel(
      id: json['id'],
      name: json['name'],
      initials: json['initials'],
      status: AttendanceStatus.values.firstWhere(
            (e) => e.toString().split('.').last == json['status'],
      ),
      note: json['note'],
    );
  }
}

enum AttendanceStatus {
  attending,
  notAttending,
  pending,
}