import 'package:get/get.dart';
import 'package:flutter/material.dart';

class PlayerRequest {
  final String id;
  final String name;
  final String position;
  final String email;
  final String teamRequested;
  final String imagePath;
  final String status;

  PlayerRequest({
    required this.id,
    required this.name,
    required this.position,
    required this.email,
    required this.teamRequested,
    required this.imagePath,
    required this.status,
  });
}

class PlayerRequestController extends GetxController {
  // Observable list of player requests
  final RxList<PlayerRequest> requests = <PlayerRequest>[].obs;

  // Loading state
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadPlayerRequests();
  }

  // Load player requests
  void loadPlayerRequests() {
    isLoading.value = true;

    // Simulated data - replace with actual API call
    requests.value = [
      PlayerRequest(
        id: '1',
        name: 'Emma Wilson',
        position: 'Midfielder',
        email: 'emma.wilson@example.com',
        teamRequested: 'Galway Senior Team',
        imagePath: 'assets/images/profile/Playerreq.jpg',
        status: 'Active Roster',
      ),
      PlayerRequest(
        id: '2',
        name: 'Sarah Johnson',
        position: 'Defender',
        email: 'sarah.johnson@example.com',
        teamRequested: 'Galway Senior Team',
        imagePath: 'assets/images/profile/Playerreq.jpg',
        status: 'Active Roster',
      ),
      PlayerRequest(
        id: '3',
        name: 'Michael Brown',
        position: 'Goalkeeper',
        email: 'michael.brown@example.com',
        teamRequested: 'Galway Senior Team',
        imagePath: 'assets/images/profile/Playerreq.jpg',
        status: 'Active Roster',
      ),
      PlayerRequest(
        id: '4',
        name: 'Jessica Davis',
        position: 'Midfielder',
        email: 'jessica.davis@example.com',
        teamRequested: 'Galway Senior Team',
        imagePath: 'assets/images/profile/Playerreq.jpg',
        status: 'Active Roster',
      ),
      PlayerRequest(
        id: '5',
        name: 'David Martinez',
        position: 'Defender',
        email: 'david.martinez@example.com',
        teamRequested: 'Galway Senior Team',
        imagePath: 'assets/images/profile/Playerreq.jpg',
        status: 'Active Roster',
      ),
      PlayerRequest(
        id: '6',
        name: 'David Martinez',
        position: 'Defender',
        email: 'david.martinez@example.com',
        teamRequested: 'Galway Senior Team',
        imagePath: 'assets/images/profile/Playerreq.jpg',
        status: 'Active Roster',
      ),
      PlayerRequest(
        id: '7',
        name: 'David Martinez',
        position: 'Defender',
        email: 'david.martinez@example.com',
        teamRequested: 'Galway Senior Team',
        imagePath: 'assets/images/profile/Playerreq.jpg',
        status: 'Active Roster',
      ),
      PlayerRequest(
        id: '8',
        name: 'David Martinez',
        position: 'Defender',
        email: 'david.martinez@example.com',
        teamRequested: 'Galway Senior Team',
        imagePath: 'assets/images/profile/Playerreq.jpg',
        status: 'Active Roster',
      ),
      PlayerRequest(
        id: '9',
        name: 'David Martinez',
        position: 'Defender',
        email: 'david.martinez@example.com',
        teamRequested: 'Galway Senior Team',
        imagePath: 'assets/images/profile/Playerreq.jpg',
        status: 'Active Roster',
      ),
    ];

    isLoading.value = false;
  }

  // Accept player request
  void acceptRequest(String requestId) {
    try {
      // TODO: Implement API call to accept request

      // Remove from list after accepting
      requests.removeWhere((request) => request.id == requestId);

      Get.back(); // Go back to list
      Get.snackbar(
        'Success',
        'Request accepted successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to accept request',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Reject player request
  void rejectRequest(String requestId) {
    try {
      // TODO: Implement API call to reject request

      // Remove from list after rejecting
      requests.removeWhere((request) => request.id == requestId);

      Get.back(); // Go back to list
      Get.snackbar(
        'Rejected',
        'Request rejected',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to reject request',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Refresh requests
  Future<void> refreshRequests() async {
    await Future.delayed(const Duration(seconds: 1));
    loadPlayerRequests();
  }
}