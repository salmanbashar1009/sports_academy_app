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

    // Handle nested userId object if present (from /team/:id endpoint)
    if (json.containsKey('userId') && json['userId'] is Map<String, dynamic>) {
      final userData = json['userId'] as Map<String, dynamic>;
      return PlayerRequest(
        id: userData['_id'] ?? '',
        name: '${userData['firstName'] ?? ''} ${userData['lastName'] ?? ''}'.trim(),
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

      // Try to get teamId from storage
      String? teamId = await storage.read(key: "teamId");
      
      if (teamId == null || teamId.isEmpty) {
        String? myCreatedTeamsString = await storage.read(key: "myCreatedTeams");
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
          'pendingStrengthCoach'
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
        pendingMembers.assignAll(allList.where((r) => r.role.toLowerCase() == 'player' || r.role.toLowerCase() == 'member').toList());
        pendingCoaches.assignAll(allList.where((r) => r.role.toLowerCase() == 'coach').toList());
        pendingStats.assignAll(allList.where((r) => r.role.toLowerCase() == 'stat' || r.role.toLowerCase() == 'statistician').toList());
        pendingSelectors.assignAll(allList.where((r) => r.role.toLowerCase() == 'selector').toList());
        pendingKitman.assignAll(allList.where((r) => r.role.toLowerCase() == 'kitman' || r.role.toLowerCase() == 'kitmanager').toList());
        pendingStrengthCoach.assignAll(allList.where((r) => r.role.toLowerCase() == 'strengthcoach').toList());
        pendingParents.assignAll(allList.where((r) => r.role.toLowerCase() == 'parent' || r.role.toLowerCase() == 'parents').toList()); // Added
        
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
      // Get teamId: check direct 'teamId' key first, fallback to 'myCreatedTeams'
      String? teamId = await storage.read(key: "teamId");

      if (teamId == null || teamId.isEmpty) {
        String? myCreatedTeamsString = await storage.read(key: "myCreatedTeams");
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
      final body = {
        "userId": requestId,
        "action": "approved",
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
        String? myCreatedTeamsString = await storage.read(key: "myCreatedTeams");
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
        "action": "reject", 
        "targetsRole": role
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
  Future<void> approvePlayerWithPosition(String userId, String position) async {
    try {
      isLoading.value = true;
      // Get teamId: check direct 'teamId' key first, fallback to 'myCreatedTeams'
      String? teamId = await storage.read(key: "teamId");

      if (teamId == null || teamId.isEmpty) {
        String? myCreatedTeamsString = await storage.read(key: "myCreatedTeams");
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
        "userId": userId,
        "action": "approved",
        "targetsRole": "player",
        "position": position
      };

      debugPrint('📤 Approving player with position: $url body: $body');

      final response = await _api.patch<Map<String, dynamic>>(
        path: url,
        data: body,
      );

      if (response != null) {
        debugPrint('✅ Player approved with position: $position');
        
        // Remove from lists locally to update UI
        pendingMembers.removeWhere((req) => req.id == userId);
        pendingParents.removeWhere((req) => req.id == userId); // Added
        requests.removeWhere((req) => req.id == userId);

        Get.back(); // Close bottom sheet
        Get.snackbar(
          'Success',
          'Player approved as $position',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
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
