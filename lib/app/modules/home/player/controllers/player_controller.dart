import 'package:bikelog_strive_app/app/data/models/add_new_session/upcoming_session_model.dart';
import 'package:get/get.dart';

class PlayerController extends GetxController {
  //TODO: Implement PlayerController

  final count = 0.obs;

  /// Observable list of upcoming sessions for the player
  final upcomingSessions = <UpcomingSession>[].obs;

  /// Observable list of completed sessions for the player
  final completedSessions = <UpcomingSession>[].obs;

  @override
  void onInit() {
    super.onInit();
    // Initialize with sample data - replace with actual API call
    _loadUpcomingSessions();
    _loadCompletedSessions();
  }

  void _loadUpcomingSessions() {
    // TODO: Replace with actual API call to fetch player sessions
    // For now, this is a placeholder
    upcomingSessions.value = [];
  }

  void _loadCompletedSessions() {
    // TODO: Replace with actual API call to fetch completed player sessions
    // For now, this is a placeholder
    completedSessions.value = [];
  }

  void increment() => count.value++;
}
