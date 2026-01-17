import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/services/api_services/api_service.dart';

class PlayerRequest {
  final String id;
  final String name;
  final String email;
  final String role;
  final String imagePath;
  final DateTime? createdAt;

  PlayerRequest({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.imagePath = 'assets/images/profile/Playerreq.jpg',
    this.createdAt,
  });

  factory PlayerRequest.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic dateStr) {
      if (dateStr == null) return null;
      try {
        if (dateStr is String) {
          return DateTime.parse(dateStr);
        }
      } catch (e) {
        return null;
      }
      return null;
    }

    return PlayerRequest(
      id: json['_id'] ?? '',
      name: '${json['firstName'] ?? ''} ${json['lastName'] ?? ''}'.trim(),
      email: json['email'] ?? '',
      role: json['role'] ?? 'player',
      createdAt: parseDate(json['createdAt']),
    );
  }

  String get formattedDate {
    if (createdAt == null) return 'Date unknown';
    final now = DateTime.now();
    final difference = now.difference(createdAt!);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        return '${difference.inMinutes} min ago';
      }
      return '${difference.inHours}h ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return createdAt!.toString().split(' ')[0];
    }
  }
}

class PlayerRequestController extends GetxController {
  final ApiService _api = ApiService();
  final storage = const FlutterSecureStorage();

  // Observable list of all pending requests
  final RxList<PlayerRequest> requests = <PlayerRequest>[].obs;

  // Pending lists by type
  final RxList<PlayerRequest> pendingMembers = <PlayerRequest>[].obs;
  final RxList<PlayerRequest> pendingCoaches = <PlayerRequest>[].obs;
  final RxList<PlayerRequest> pendingStats = <PlayerRequest>[].obs;
  final RxList<PlayerRequest> pendingSelectors = <PlayerRequest>[].obs;
  final RxList<PlayerRequest> pendingKitman = <PlayerRequest>[].obs;
  final RxList<PlayerRequest> pendingStrengthCoach = <PlayerRequest>[].obs;

  // Loading state
  final RxBool isLoading = false.obs;
  final RxString teamName = ''.obs;

  // For permissions
  final Rx<PlayerRequest?> selectedRequest = Rx<PlayerRequest?>(null);
  final RxMap<String, bool> permissions = <String, bool>{}.obs;

  @override
  void onInit() {
    super.onInit();
    loadPlayerRequests();
  }

  // Load pending requests from API
  Future<void> loadPlayerRequests() async {
    try {
      isLoading.value = true;

      // Get team ID from storage
      String? myCreatedTeamsString = await storage.read(key: "myCreatedTeams");

      if (myCreatedTeamsString == null || myCreatedTeamsString.isEmpty) {
        debugPrint('❌ Team ID not found in storage');
        isLoading.value = false;
        return;
      }

      List<dynamic> teamIds = jsonDecode(myCreatedTeamsString);
      if (teamIds.isEmpty) {
        debugPrint('❌ Team IDs list is empty');
        isLoading.value = false;
        return;
      }

      String teamId = teamIds[0];
      debugPrint('📡 Fetching team details and pending requests for: $teamId');

      final response = await _api.get<Map<String, dynamic>>(
        path: "/team/$teamId",
      );

      if (response != null) {
        debugPrint('✅ Received team response');

        // Extract data from response wrapper if present
        Map<String, dynamic> responseData = response;
        if (response.containsKey('data') &&
            response['data'] is Map<String, dynamic>) {
          responseData = response['data'];
        }

        // Get team name
        teamName.value = responseData['teamName'] ?? 'Team';

        // Parse pending members
        if (responseData['pendingMembers'] is List) {
          pendingMembers.assignAll(
            (responseData['pendingMembers'] as List)
                .map((e) => PlayerRequest.fromJson(e))
                .toList(),
          );
        }

        // Parse pending coaches
        if (responseData['pendingCoaches'] is List) {
          pendingCoaches.assignAll(
            (responseData['pendingCoaches'] as List)
                .map((e) => PlayerRequest.fromJson(e))
                .toList(),
          );
        }

        // Parse pending stats
        if (responseData['pendingStats'] is List) {
          pendingStats.assignAll(
            (responseData['pendingStats'] as List)
                .map((e) => PlayerRequest.fromJson(e))
                .toList(),
          );
        }

        // Parse pending selectors
        if (responseData['pendingSelectors'] is List) {
          pendingSelectors.assignAll(
            (responseData['pendingSelectors'] as List)
                .map((e) => PlayerRequest.fromJson(e))
                .toList(),
          );
        }

        // Parse pending kitman
        if (responseData['pendingKitman'] is List) {
          pendingKitman.assignAll(
            (responseData['pendingKitman'] as List)
                .map((e) => PlayerRequest.fromJson(e))
                .toList(),
          );
        }

        // Parse pending strength coach
        if (responseData['pendingStrengthCoach'] is List) {
          pendingStrengthCoach.assignAll(
            (responseData['pendingStrengthCoach'] as List)
                .map((e) => PlayerRequest.fromJson(e))
                .toList(),
          );
        }

        // Combine all pending requests for display
        final allRequests = [
          ...pendingMembers,
          ...pendingCoaches,
          ...pendingStats,
          ...pendingSelectors,
          ...pendingKitman,
          ...pendingStrengthCoach,
        ];
        requests.assignAll(allRequests);

        debugPrint('✅ Loaded ${requests.length} total pending requests');
      }
    } catch (e) {
      debugPrint('❌ Error loading requests: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Accept player request
  void initiateApproval(PlayerRequest request) {
    // Roles that need permissions
    final rolesNeedingPermissions = [
      'coach',
      'stat',
      'selector',
      'kitman',
      'strengthcoach',
    ];

    if (rolesNeedingPermissions.contains(request.role.toLowerCase())) {
      selectedRequest.value = request;
      _initializePermissions();
    } else {
      // Direct approval for Player and Family members
      _performApproval(request.id, request.role, null);
    }
  }

  void _initializePermissions() {
    permissions.assignAll({
      'View Team Data': false,
      'Edit Team Info': false,
      'Manage Members': false,
      'View Analytics': false,
      'Create Sessions': false,
      'Edit Sessions': false,
      'View Reports': false,
      'Export Data': false,
      'Manage Permissions': false,
    });
  }

  String _getPermissionString() {
    List<String> permValues = [];
    permissions.forEach((key, value) {
      permValues.add(value ? '1' : '0');
    });
    return permValues.join('');
  }

  void approveWithPermissions() async {
    final request = selectedRequest.value;
    if (request == null) return;

    String permissionString = _getPermissionString();
    await _performApproval(request.id, request.role, permissionString);
    selectedRequest.value = null;
  }

  Future<void> _performApproval(
    String requestId,
    String role,
    String? permissions,
  ) async {
    try {
      String? myCreatedTeamsString = await storage.read(key: "myCreatedTeams");

      if (myCreatedTeamsString == null || myCreatedTeamsString.isEmpty) {
        Get.snackbar(
          'Error',
          'Team ID not found',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      List<dynamic> teamIds = jsonDecode(myCreatedTeamsString);
      String teamId = teamIds[0];

      final url = "/team/$teamId/$requestId";
      final body = {
        "action": "approve",
        "targetsRole": role,
        if (permissions != null) "permissions": permissions,
      };

      debugPrint('📤 Approving request: $url with body: $body');

      final response = await _api.patch<Map<String, dynamic>>(
        path: url,
        data: body,
      );

      if (response != null) {
        debugPrint('✅ Request approved');
        // Remove from appropriate list
        pendingMembers.removeWhere((req) => req.id == requestId);
        pendingCoaches.removeWhere((req) => req.id == requestId);
        pendingStats.removeWhere((req) => req.id == requestId);
        pendingSelectors.removeWhere((req) => req.id == requestId);
        pendingKitman.removeWhere((req) => req.id == requestId);
        pendingStrengthCoach.removeWhere((req) => req.id == requestId);
        requests.removeWhere((req) => req.id == requestId);

        Get.back();
        Get.snackbar(
          'Success',
          'Request approved successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
      }
    } catch (e) {
      debugPrint('❌ Error approving request: $e');
      Get.snackbar(
        'Error',
        'Failed to approve request',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Reject player request
  Future<void> rejectRequest(String requestId, String role) async {
    try {
      String? myCreatedTeamsString = await storage.read(key: "myCreatedTeams");

      if (myCreatedTeamsString == null || myCreatedTeamsString.isEmpty) {
        Get.snackbar(
          'Error',
          'Team ID not found',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      List<dynamic> teamIds = jsonDecode(myCreatedTeamsString);
      String teamId = teamIds[0];

      final url = "/team/$teamId/$requestId";
      final body = {"action": "reject", "targetsRole": role};

      debugPrint('📤 Rejecting request: $url');

      final response = await _api.patch<Map<String, dynamic>>(
        path: url,
        data: body,
      );

      if (response != null) {
        debugPrint('✅ Request rejected');
        // Remove from appropriate list
        pendingMembers.removeWhere((req) => req.id == requestId);
        pendingCoaches.removeWhere((req) => req.id == requestId);
        pendingStats.removeWhere((req) => req.id == requestId);
        pendingSelectors.removeWhere((req) => req.id == requestId);
        pendingKitman.removeWhere((req) => req.id == requestId);
        pendingStrengthCoach.removeWhere((req) => req.id == requestId);
        requests.removeWhere((req) => req.id == requestId);

        Get.snackbar(
          'Rejected',
          'Request rejected successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
      }
    } catch (e) {
      debugPrint('❌ Error rejecting request: $e');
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
    await loadPlayerRequests();
  }
}
