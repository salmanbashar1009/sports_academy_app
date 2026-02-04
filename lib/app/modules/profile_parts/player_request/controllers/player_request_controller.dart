// ignore_for_file: dead_code, unused_element

import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/services/api_services/api_service.dart';
import '../../../../core/services/api_services/api_exception.dart';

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

    // Handle nested userId object if present (from /team/:id endpoint)
    if (json.containsKey('userId') && json['userId'] is Map<String, dynamic>) {
      final userData = json['userId'] as Map<String, dynamic>;
      return PlayerRequest(
        id: userData['_id'] ?? '',
        name: '${userData['firstName'] ?? ''} ${userData['lastName'] ?? ''}'
            .trim(),
        email: userData['email'] ?? '',
        role: userData['role'] ?? 'player',
        createdAt: parseDate(json['joinedAt'] ?? json['createdAt']),
      );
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

  // Pending lists by type (preserved for backward compatibility if needed)
  final RxList<PlayerRequest> pendingMembers = <PlayerRequest>[].obs;
  final RxList<PlayerRequest> pendingCoaches = <PlayerRequest>[].obs;
  final RxList<PlayerRequest> pendingStats = <PlayerRequest>[].obs;
  final RxList<PlayerRequest> pendingSelectors = <PlayerRequest>[].obs;
  final RxList<PlayerRequest> pendingKitman = <PlayerRequest>[].obs;
  final RxList<PlayerRequest> pendingStrengthCoach = <PlayerRequest>[].obs;
  final RxList<PlayerRequest> pendingParents = <PlayerRequest>[].obs; // Added

  // Loading state
  final RxBool isLoading = false.obs;
  final RxString teamName = ''.obs;
  final RxString teamSport =
      'Soccer (Association Football)'.obs; // Default sport

  // For permissions
  final Rx<PlayerRequest?> selectedRequest = Rx<PlayerRequest?>(null);
  final RxMap<String, bool> permissions = <String, bool>{}.obs;

  // Role selection
  final RxString selectedRole = 'Coach'.obs;
  final List<String> roleOptions = [
    'Coach',
    'Stats',
    'Selector',
    'Strength & Conditioning coach',
  ];

  // Position selection for players
  final RxString selectedPosition = 'Forward'.obs;
  final List<String> positionOptions = [
    'Forward',
    'Midfielder',
    'Defender',
    'Goalkeeper',
  ];

  @override
  void onInit() {
    super.onInit();
    loadPlayerRequests();
  }

  // Load pending requests from API
  Future<void> loadPlayerRequests() async {
    try {
      isLoading.value = true;

      // Try to get teamId from storage
      String? teamId = await storage.read(key: "teamId");

      if (teamId == null || teamId.isEmpty) {
        String? myCreatedTeamsString = await storage.read(
          key: "myCreatedTeams",
        );
        if (myCreatedTeamsString != null && myCreatedTeamsString.isNotEmpty) {
          try {
            List<dynamic> teamIds = jsonDecode(myCreatedTeamsString);
            if (teamIds.isNotEmpty) {
              teamId = teamIds[0];
            }
          } catch (e) {
            debugPrint('❌ Error parsing teamIds: $e');
          }
        }
      }

      if (teamId == null || teamId.isEmpty) {
        debugPrint('❌ Team ID not found in storage');
        isLoading.value = false;
        return;
      }

      debugPrint('📡 Fetching team details for pending members: $teamId');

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

        // Update team name
        teamName.value = responseData['teamName'] ?? 'Team';

        // Create a list to hold all found pending requests
        final List<PlayerRequest> allPendingRequests = [];

        // Helper to parse a list and filter for pending status
        void parseAndAddPending(dynamic listData) {
          if (listData is List) {
            for (var item in listData) {
              if (item is Map<String, dynamic>) {
                // If the item has a 'status' field, check if it's pending
                if (item.containsKey('status')) {
                  if (item['status'].toString().toLowerCase() == 'pending') {
                    allPendingRequests.add(PlayerRequest.fromJson(item));
                  }
                }
                // If it's a direct user object (like in pendingCoaches), it's implicitly pending
                else {
                  allPendingRequests.add(PlayerRequest.fromJson(item));
                }
              }
            }
          }
        }

        // 1. Check the general 'members' list (used in newest API)
        parseAndAddPending(responseData['members']);

        // 2. Check category-specific pending lists (used in some API versions)
        final categoryKeys = [
          'pendingMembers',
          'pendingCoaches',
          'pendingStats',
          'pendingSelectors',
          'pendingKitman',
          'pendingStrengthCoach',
        ];
        for (var key in categoryKeys) {
          parseAndAddPending(responseData[key]);
        }

        // Remove duplicates (by ID) just in case an item appears in multiple lists
        final Map<String, PlayerRequest> uniqueRequests = {};
        for (var req in allPendingRequests) {
          if (req.id.isNotEmpty) {
            uniqueRequests[req.id] = req;
          }
        }

        final allList = uniqueRequests.values.toList();
        requests.assignAll(allList);

        // Populate category lists for backward compatibility in RequestView
        pendingMembers.assignAll(
          allList
              .where(
                (r) =>
                    r.role.toLowerCase() == 'player' ||
                    r.role.toLowerCase() == 'member',
              )
              .toList(),
        );
        pendingCoaches.assignAll(
          allList.where((r) => r.role.toLowerCase() == 'coach').toList(),
        );
        pendingStats.assignAll(
          allList
              .where(
                (r) =>
                    r.role.toLowerCase() == 'stat' ||
                    r.role.toLowerCase() == 'statistician',
              )
              .toList(),
        );
        pendingSelectors.assignAll(
          allList.where((r) => r.role.toLowerCase() == 'selector').toList(),
        );
        pendingKitman.assignAll(
          allList
              .where(
                (r) =>
                    r.role.toLowerCase() == 'kitman' ||
                    r.role.toLowerCase() == 'kitmanager',
              )
              .toList(),
        );
        pendingStrengthCoach.assignAll(
          allList
              .where((r) => r.role.toLowerCase() == 'strengthcoach')
              .toList(),
        );
        pendingParents.assignAll(
          allList
              .where(
                (r) =>
                    r.role.toLowerCase() == 'parent' ||
                    r.role.toLowerCase() == 'parents',
              )
              .toList(),
        ); // Added

        debugPrint('✅ Total pending requests loaded: ${requests.length}');
      }
    } catch (e) {
      debugPrint('❌ Error loading team requests: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Accept player request
  void initiateApproval(PlayerRequest request) {
    // Set selected request for all roles
    selectedRequest.value = request;

    // Roles that need permissions
    final rolesNeedingPermissions = [
      'coach',
      'stat',
      'selector',
      'kitman',
      'strengthcoach',
    ];

    if (rolesNeedingPermissions.contains(request.role.toLowerCase())) {
      // Set the role in dropdown
      // Map the request role to dropdown options
      switch (request.role.toLowerCase()) {
        case 'coach':
          selectedRole.value = 'Coach';
          break;
        case 'stat':
          selectedRole.value = 'Stats';
          break;
        case 'selector':
          selectedRole.value = 'Selector';
          break;
        default:
          selectedRole.value = 'Coach'; // Default
      }

      _initializePermissions();
    } else {
      // For players, just set selectedRequest
      // Position bottom sheet will be shown from view
      selectedPosition.value = 'Forward'; // Reset to default
    }
  }

  void _initializePermissions() {
    permissions.assignAll({
      'createEditSessions': false,
      'manageAttendance': false,
      'approvedPlayer': false,
      'inputMatchState': false,
      'selectTeam': false,
      'viewAnalytics': false,
      'postAnnouncement': false,
      'logInjuries': false,
      'viewPlayerProfile': false,
    });
  }

  // Convert dropdown role to API format
  String _convertRoleToApiFormat(String dropdownRole) {
    switch (dropdownRole) {
      case 'Coach':
        return 'coach';
      case 'Stats':
        return 'stat';
      case 'Selector':
        return 'selector';
      case 'Strength & Conditioning coach':
        return 'strengthCoach';
      default:
        return dropdownRole.toLowerCase();
    }
  }

  void approveWithPermissions() async {
    final request = selectedRequest.value;
    if (request == null) return;

    try {
      // Get teamId
      String? teamId = await storage.read(key: "teamId");
      if (teamId == null || teamId.isEmpty) {
        String? myCreatedTeamsString = await storage.read(
          key: "myCreatedTeams",
        );
        if (myCreatedTeamsString != null && myCreatedTeamsString.isNotEmpty) {
          List<dynamic> teamIds = jsonDecode(myCreatedTeamsString);
          if (teamIds.isNotEmpty) {
            teamId = teamIds[0];
          }
        }
      }

      if (teamId == null || teamId.isEmpty) {
        Get.snackbar(
          'Error',
          'Team ID not found',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      // Convert dropdown role to API format
      String apiRole = _convertRoleToApiFormat(selectedRole.value);

      // Prepare approval data
      final approvalData = {
        "userId": request.id,
        "action": "approved",
        "targetsRole": apiRole, // Use converted API role format
        "permissions": {
          "createEditSessions": permissions['createEditSessions'] ?? false,
          "manageAttendance": permissions['manageAttendance'] ?? false,
          "approvedPlayer": permissions['approvedPlayer'] ?? false,
          "inputMatchState": permissions['inputMatchState'] ?? false,
          "selectTeam": permissions['selectTeam'] ?? false,
          "viewAnalytics": permissions['viewAnalytics'] ?? false,
          "postAnnouncement": permissions['postAnnouncement'] ?? false,
          "logInjuries": permissions['logInjuries'] ?? false,
          "viewPlayerProfile": permissions['viewPlayerProfile'] ?? false,
        },
      };

      debugPrint('📡 Approving request with data: $approvalData');
      debugPrint('📡 API endpoint: /team/$teamId/approval');

      // PATCH request to approve with permissions
      final response = await _api.patch<Map<String, dynamic>>(
        path: "/team/$teamId/approval",
        data: approvalData,
      );

      debugPrint('✅ Approval response: $response');

      // Remove from lists
      pendingMembers.removeWhere((req) => req.id == request.id);
      pendingParents.removeWhere((req) => req.id == request.id);
      pendingCoaches.removeWhere((req) => req.id == request.id);
      pendingStats.removeWhere((req) => req.id == request.id);
      pendingSelectors.removeWhere((req) => req.id == request.id);
      pendingKitman.removeWhere((req) => req.id == request.id);
      pendingStrengthCoach.removeWhere((req) => req.id == request.id);
      requests.removeWhere((req) => req.id == request.id);

      Get.back(); // Close bottom sheet

      Get.snackbar(
        'Success',
        'Request approved successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      // Refresh the list
      await loadPlayerRequests();
      selectedRequest.value = null;
    } on ApiException catch (e) {
      debugPrint('❌ API Error: ${e.message}');
      debugPrint('❌ Status Code: ${e.statusCode}');
      debugPrint('❌ Error Details: ${e.toString()}');

      Get.snackbar(
        'Error',
        e.message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );
    } catch (e) {
      debugPrint('❌ Error approving request: $e');
      debugPrint('❌ Error type: ${e.runtimeType}');

      Get.snackbar(
        'Error',
        'Failed to approve request: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );
    }
  }

  Future<void> _performApproval(
    String requestId,
    String role,
    String? permissions,
  ) async {
    try {
      // Get teamId: check direct 'teamId' key first, fallback to 'myCreatedTeams'
      String? teamId = await storage.read(key: "teamId");

      if (teamId == null || teamId.isEmpty) {
        String? myCreatedTeamsString = await storage.read(
          key: "myCreatedTeams",
        );
        if (myCreatedTeamsString != null && myCreatedTeamsString.isNotEmpty) {
          List<dynamic> teamIds = jsonDecode(myCreatedTeamsString);
          if (teamIds.isNotEmpty) {
            teamId = teamIds[0];
          }
        }
      }

      if (teamId == null || teamId.isEmpty) {
        Get.snackbar(
          'Error',
          'Team ID not found',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      final url = "/team/$teamId/approval";

      // For players, don't send permissions field at all
      final body = {
        "userId": requestId,
        "action": "approved",
        "targetsRole": role,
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
        pendingParents.removeWhere((req) => req.id == requestId); // Added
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
  Future<void> rejectRequest(String userId, String role) async {
    try {
      isLoading.value = true;
      // Get teamId: check direct 'teamId' key first, fallback to 'myCreatedTeams'
      String? teamId = await storage.read(key: "teamId");

      if (teamId == null || teamId.isEmpty) {
        String? myCreatedTeamsString = await storage.read(
          key: "myCreatedTeams",
        );
        if (myCreatedTeamsString != null && myCreatedTeamsString.isNotEmpty) {
          try {
            List<dynamic> teamIds = jsonDecode(myCreatedTeamsString);
            if (teamIds.isNotEmpty) {
              teamId = teamIds[0];
            }
          } catch (e) {
            debugPrint('❌ Error parsing teamIds: $e');
          }
        }
      }

      if (teamId == null || teamId.isEmpty) {
        Get.snackbar(
          'Error',
          'Team ID not found',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        isLoading.value = false;
        return;
      }

      // New endpoint structure
      final url = "/team/$teamId/approval";

      final body = {
        "userId": userId,
        "action": "rejected",
        "targetsRole": role.toLowerCase(),
        if (role.toLowerCase() == 'player')
          "position": selectedPosition.value.toLowerCase(),
      };

      debugPrint('📤 Rejecting request: $url body: $body');

      final response = await _api.patch<Map<String, dynamic>>(
        path: url,
        data: body,
      );

      if (response != null) {
        debugPrint('✅ Request rejected');
        // Remove from appropriate lists
        pendingMembers.removeWhere((req) => req.id == userId);
        pendingParents.removeWhere((req) => req.id == userId); // Added
        pendingCoaches.removeWhere((req) => req.id == userId);
        pendingStats.removeWhere((req) => req.id == userId);
        pendingSelectors.removeWhere((req) => req.id == userId);
        pendingKitman.removeWhere((req) => req.id == userId);
        pendingStrengthCoach.removeWhere((req) => req.id == userId);
        requests.removeWhere((req) => req.id == userId);

        Get.snackbar(
          'Rejected',
          'Request rejected successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );

        // Silent refresh of the pending requests list
        debugPrint('🔄 Refreshing pending requests...');
        await loadPlayerRequests();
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
    } finally {
      isLoading.value = false;
    }
  }

  // Approve player with position
  Future<void> approvePlayerWithPosition() async {
    final request = selectedRequest.value;
    if (request == null) return;

    try {
      isLoading.value = true;
      // Get teamId: check direct 'teamId' key first, fallback to 'myCreatedTeams'
      String? teamId = await storage.read(key: "teamId");

      if (teamId == null || teamId.isEmpty) {
        String? myCreatedTeamsString = await storage.read(
          key: "myCreatedTeams",
        );
        if (myCreatedTeamsString != null && myCreatedTeamsString.isNotEmpty) {
          try {
            List<dynamic> teamIds = jsonDecode(myCreatedTeamsString);
            if (teamIds.isNotEmpty) {
              teamId = teamIds[0];
            }
          } catch (e) {
            debugPrint('❌ Error parsing teamIds: $e');
          }
        }
      }

      if (teamId == null || teamId.isEmpty) {
        Get.snackbar(
          'Error',
          'Team ID not found',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        isLoading.value = false;
        return;
      }

      // Matches user provided endpoint structure: /api/v1/team/TEAM_ID/approval
      final url = "/team/$teamId/approval";

      final body = {
        "userId": request.id,
        "action": "approved",
        "targetsRole": "player",
        "position": selectedPosition.value.toLowerCase(),
      };

      debugPrint('📤 Approving player with position: $url body: $body');

      final response = await _api.patch<Map<String, dynamic>>(
        path: url,
        data: body,
      );

      if (response != null) {
        debugPrint(
          '✅ Player approved with position: ${selectedPosition.value}',
        );

        // Remove from lists locally to update UI
        pendingMembers.removeWhere((req) => req.id == request.id);
        pendingParents.removeWhere((req) => req.id == request.id);
        requests.removeWhere((req) => req.id == request.id);

        Get.back(); // Close bottom sheet
        Get.snackbar(
          'Success',
          'Player approved as ${selectedPosition.value}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );

        // Refresh and reset
        await loadPlayerRequests();
        selectedRequest.value = null;
      }
    } catch (e) {
      debugPrint('❌ Error approving player: $e');
      Get.snackbar(
        'Error',
        'Failed to approve player',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Refresh requests
  Future<void> refreshRequests() async {
    await loadPlayerRequests();
  }
}
