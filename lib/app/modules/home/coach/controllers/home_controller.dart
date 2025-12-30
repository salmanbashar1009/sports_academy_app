import 'package:bikelog_strive_app/app/core/constants/app_images.dart';
import 'package:bikelog_strive_app/app/data/models/home/approval_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/services/api_services/api_service.dart';
import '../../../team/team_player_&_profile/modules/data/models/team_response_model.dart';
import '../../../../data/models/home/player_model.dart';
import '../../../../data/models/home/session_model.dart';
import '../../../../routes/app_pages.dart';



class HomeController extends GetxController {
  //TODO: Implement HomeController
  var sessions = <Session>[].obs;
  var teamMembers = <TeamMember>[].obs;
  final storage = const FlutterSecureStorage();
  final ApiService _api = ApiService();

  @override
  void onInit() {
    super.onInit();
    _loadDummyData();
    _loadDummyApprovals();
    fetchTeamMembers();
  }

  Future<void> fetchTeamMembers() async {
    try {
      String? myCreatedTeamsString = await storage.read(key: "myCreatedTeams");

      if (myCreatedTeamsString != null && myCreatedTeamsString.isNotEmpty) {
        List<dynamic> teamIds = jsonDecode(myCreatedTeamsString);

        if (teamIds.isNotEmpty) {
          String teamId = teamIds[0];
          
          final response = await _api.get<Map<String, dynamic>>(
            path: "/team/$teamId",
          );

          if (response != null) {
              Map<String, dynamic> responseData = response;
               if (response.containsKey('data') && response['data'] is Map<String, dynamic>) {
                 responseData = response['data'];
               }
             final teamResponse = TeamResponse.fromJson(responseData);
             teamMembers.assignAll(teamResponse.teamMembers);
             
             // Map TeamMember to Player model for UI compatibility if needed, 
             // OR update UI to use TeamMember directly. 
             // For now, let's map it to the existing 'players' list which the UI uses.
             
             final mappedPlayers = teamMembers.map((member) => Player(
               name: member.firstName + (member.lastName.isNotEmpty ? " ${member.lastName}" : ""), 
               position: "Player", // Default as position missing in API response sample
               attendance: member.attendance.toDouble(),
             )).toList();

             debugPrint("Mapped ${mappedPlayers.length} players from API");

             players.assignAll(mappedPlayers);
          }
        }
      }
    } catch (e) {
      debugPrint("Error fetching team members: $e");
    }
  }

  void _loadDummyData() {
    sessions.assignAll([
      Session(
        type: "Training",
        dateTime: 'Thu, May 9 • 7:00 AM',
        location: "Main Field",
        coach: "Sarah Johnson",
      ),
      Session(
        type: "Match",
        dateTime: 'Thu, May 9 • 7:00 AM',
        location: "Stadium A",
        coach: "Mike Roberts",
      ),
      Session(
        type: "Match vs Rebels",
        dateTime: 'Thu, May 9 • 7:00 AM',
        location: "Stadium A",
        coach: "Mike Roberts",
        opponent: "Rebels",
      ),
      Session(
        type: "Personal",
        dateTime: 'Thu, May • 9 7:00 AM',
        location: "GymX",
        coach: "Mike Roberts",
      ),
    ]);
  }

  /// Approval section
  var approvals = <Approval>[].obs;
  var pendingCount = 0.obs;

  void _loadDummyApprovals() {
    approvals.assignAll([
      Approval(
        imagePath: AppImages.onboardingFourth,
        name: 'Alice Johnson',
        email: 'alice@example.com',
        role: 'Player',
      ),
      Approval(
        imagePath: AppImages.onboardingFourth,
        name: 'John Doe',
        email: 'jonh@example.com',
        role: 'Player',
      ),
      Approval(
        imagePath: AppImages.onboardingFourth,
        name: 'Emma Wilson',
        email: 'emma@example.com',
        role: 'Player',
      ),
      Approval(
        imagePath: AppImages.onboardingFourth,
        name: 'Neymar Jr.',
        email: 'neymar@example.com',
        role: 'Player',
      ),
      Approval(
        imagePath: AppImages.onboardingFourth,
        name: 'Christiano Ronaldo',
        email: 'ronaldo@example.com',
        role: 'Player',
      ),
      Approval(
        imagePath: AppImages.onboardingFourth,
        name: 'Lionel Messi',
        email: 'messi@example.com',
        role: 'Player',
      ),
    ]);
    pendingCount.value = approvals.length;
  }

  void approveItem(int index) {
    approvals.removeAt(index);
    pendingCount.value = approvals.length;
    Get.snackbar('Success', 'Approval granted',
        snackPosition: SnackPosition.BOTTOM);
  }

  void rejectItem(int index) {
    approvals.removeAt(index);
    pendingCount.value = approvals.length;
    Get.snackbar('Success', 'Approval rejected',
        snackPosition: SnackPosition.BOTTOM);
  }

  /// Position dropdown controller
  final positionController = TextEditingController();
  final RxString selectedPosition = 'All Positions'.obs;
  final List<String> positions = [
    'All Positions',
    'Forward',
    'Midfielder',
    'Defender',
    'Goalkeeper',
  ];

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
    Get.toNamed(Routes.editSession);
    Get.snackbar("Edit", "Editing ${sessions[index]} at index $index");
  }

  void cancelSession(int index) {
    sessions.removeAt(index);
    Get.snackbar("Cancel", "Canceling ${sessions[index]} at index $index");
  }

  void viewSession(int index) {
    Get.toNamed(Routes.sessionDetails);
    Get.snackbar("View", "Viewing ${players[index]} at index $index");
  }




  /// player session controller



  final isLoading = false.obs;
  final selectedAttendance = 'Mark as Attendance'.obs;



  void onViewPressed() {
    Get.snackbar(
      'View',
      'Opening training session details...',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void onAttendancePressed() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildAttendanceOption('Mark as Present'),
            _buildAttendanceOption('Mark as Absent'),
            _buildAttendanceOption('Mark as Late'),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Get.back(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[300],
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.black87),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceOption(String option) {
    return InkWell(
      onTap: () {
        selectedAttendance.value = option;
        Get.back();
        Get.snackbar(
          'Attendance',
          '$option selected',
          snackPosition: SnackPosition.BOTTOM,
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 15),
        child: Text(
          option,
          style: const TextStyle(fontSize: 16),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }



}
