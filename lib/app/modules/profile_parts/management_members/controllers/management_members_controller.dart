import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/services/api_services/api_service.dart';
import '../views/widgets/assign_capabilities_dialog.dart';

class ManagementMember {
  final String id;
  final String userId;
  final String name;
  final String email;
  final String role;
  final String status;
  final String? profilePicture;

  ManagementMember({
    required this.id,
    required this.userId,
    required this.name,
    required this.email,
    required this.role,
    required this.status,
    this.profilePicture,
  });

  factory ManagementMember.fromJson(Map<String, dynamic> json) {
    // Handle nested userId object structure from API
    if (json.containsKey('userId') && json['userId'] is Map<String, dynamic>) {
      final userData = json['userId'] as Map<String, dynamic>;
      final firstName = userData['firstName']?.toString() ?? '';
      final lastName = userData['lastName']?.toString() ?? '';

      return ManagementMember(
        id: userData['_id']?.toString() ?? '',
        userId: userData['_id']?.toString() ?? '',
        name: '$firstName $lastName'.trim(),
        email: userData['email']?.toString() ?? '',
        role: userData['role']?.toString() ?? '',
        status: json['status']?.toString() ?? '', // Status is in parent object
        profilePicture: userData['profilePicture']?.toString(),
      );
    }

    // Fallback for direct user object (if structure changes)
    return ManagementMember(
      id: json['_id']?.toString() ?? '',
      userId: json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Unknown',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      profilePicture: json['profilePicture']?.toString(),
    );
  }

  String get initials {
    if (name.isEmpty) return '?';
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name[0].toUpperCase();
  }
}

class ManagementMembersController extends GetxController {
  final ApiService _apiService = ApiService();
  final FlutterSecureStorage storage = const FlutterSecureStorage();

  var isLoading = true.obs;
  var members = <ManagementMember>[].obs;
  var errorMessage = ''.obs;

  // Permissions management
  var permissions = <String, bool>{}.obs;
  var currentEditingMember = Rx<ManagementMember?>(null);

  @override
  void onInit() {
    super.onInit();
    loadManagementMembers();
  }

  Future<void> loadManagementMembers() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      // Get teamId from storage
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
        errorMessage.value = 'No team found';
        isLoading.value = false;
        return;
      }

      debugPrint('📡 Fetching management members for team: $teamId');

      // Fetch team data with timeout
      final responseData = await _apiService
          .get<Map<String, dynamic>>(path: "/team/$teamId")
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () =>
                throw Exception('API request timed out after 15 seconds'),
          );

      debugPrint('✅ Response received: $responseData');

      if (responseData == null) {
        errorMessage.value = 'No response from server';
        isLoading.value = false;
        return;
      }

      // Extract team data - check if it's wrapped in a 'data' field
      Map<String, dynamic>? teamData;
      if (responseData.containsKey('data') &&
          responseData['data'] is Map<String, dynamic>) {
        teamData = responseData['data'] as Map<String, dynamic>;
        debugPrint('📦 Extracted data from wrapper');
      } else {
        teamData = responseData;
        debugPrint('📦 Using response directly as team data');
      }

      if (teamData['members'] != null) {
        final List<dynamic> membersData = teamData['members'];

        debugPrint('📋 Total members in response: ${membersData.length}');

        // Filter members:
        // 1. Exclude "player" and "parent" roles
        // 2. Exclude "pending" and "rejected" status
        // 3. Only show "approved" or "approve" status
        final filteredMembers = membersData.where((member) {
          // Get role from nested userId object
          String role = '';
          if (member['userId'] != null &&
              member['userId'] is Map<String, dynamic>) {
            role = member['userId']['role']?.toString().toLowerCase() ?? '';
          } else {
            role = member['role']?.toString().toLowerCase() ?? '';
          }

          final status = member['status']?.toString().toLowerCase() ?? '';

          debugPrint('🔍 Checking member - Role: $role, Status: $status');

          // Exclude player and parent roles
          if (role == 'player' || role == 'parent' || role == 'parents') {
            debugPrint('❌ Excluded: player/parent role');
            return false;
          }

          // Only include approved or approve status
          if (status != 'approved' && status != 'approve') {
            debugPrint('❌ Excluded: status is $status (not approved/approve)');
            return false;
          }

          debugPrint('✅ Included: $role with status $status');
          return true;
        }).toList();

        debugPrint(
          '✅ Filtered ${filteredMembers.length} management members from ${membersData.length} total',
        );

        members.value = filteredMembers
            .map((json) => ManagementMember.fromJson(json))
            .toList();

        debugPrint('✅ Loaded ${members.length} management members');

        if (members.isEmpty) {
          debugPrint('⚠️ Warning: No management members found after filtering');
        }
      } else {
        errorMessage.value = 'No members data found in response';
        debugPrint(
          '❌ No members array in response. Response keys: ${teamData.keys.toList()}',
        );
      }
    } catch (e, stackTrace) {
      debugPrint('❌ Error loading management members: $e');
      debugPrint('Stack trace: $stackTrace');
      errorMessage.value = 'Failed to load members: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshMembers() async {
    await loadManagementMembers();
  }

  void editMember(ManagementMember member) {
    currentEditingMember.value = member;
    debugPrint('Edit member: ${member.name}');

    // Show the assign capabilities dialog
    Get.dialog(
      AssignCapabilitiesDialog(member: member),
      barrierDismissible: true,
    );
  }

  void initializePermissionsForMember(ManagementMember member) {
    // Initialize with default values (all false)
    permissions.assignAll({
      'createEditSessions': false,
      'manageAttendance': false,
      'approvedPlayer': false,
      'selectTeam': false,
      'inputMatchState': false,
      'viewAnalytics': false,
      'postAnnouncement': false,
      'logInjuries': false,
      'viewPlayerProfile': false,
    });

    // TODO: Load existing permissions from API if available
    debugPrint('Initialized permissions for ${member.name}');
  }

  void togglePermission(String key, bool value) {
    permissions[key] = value;
    debugPrint('Permission $key set to $value');
  }

  void selectAllPermissions() {
    permissions.updateAll((key, value) => true);
    debugPrint('All permissions selected');
  }

  void resetToDefaults() {
    permissions.updateAll((key, value) => false);
    debugPrint('Permissions reset to defaults');
  }

  Future<void> savePermissions(ManagementMember member) async {
    try {
      debugPrint('Saving permissions for ${member.name}');
      debugPrint('Permissions: $permissions');

      // Get teamId from storage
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

      // Prepare permissions object matching API structure
      final permissionsData = {
        'createEditSessions': permissions['createEditSessions'] ?? false,
        'manageAttendance': permissions['manageAttendance'] ?? false,
        'approvedPlayer': permissions['approvedPlayer'] ?? false,
        'selectTeam': permissions['selectTeam'] ?? false,
        'inputMatchState': permissions['inputMatchState'] ?? false,
        'viewAnalytics': permissions['viewAnalytics'] ?? false,
        'postAnnouncement': permissions['postAnnouncement'] ?? false,
        'logInjuries': permissions['logInjuries'] ?? false,
        'viewPlayerProfile': permissions['viewPlayerProfile'] ?? false,
      };

      // TODO: Make API call to update permissions
      // Example endpoint: PATCH /team/:teamId/members/:userId/permissions
      final response = await _apiService.patch<Map<String, dynamic>>(
        path: "/team/$teamId/members/${member.userId}/permissions",
        data: {'permissions': permissionsData},
      );

      if (response != null) {
        Get.back(); // Close dialog
        Get.snackbar(
          'Success',
          'Permissions updated successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
        );

        // Refresh the members list
        await refreshMembers();
      }
    } catch (e) {
      debugPrint('❌ Error saving permissions: $e');
      Get.snackbar(
        'Error',
        'Failed to update permissions: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
    }
  }
}
