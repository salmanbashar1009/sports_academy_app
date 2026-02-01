import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../../core/services/api_services/api_service.dart';
import '../data/models/team_response_model.dart';

class TeamModulesController extends GetxController {
  final ApiService _api = ApiService();
  final storage = const FlutterSecureStorage();

  var isLoading = false.obs;
  var approvedMembers = <TeamMember>[].obs;
  var pendingMembers = <TeamMember>[].obs;
  var teamData = Rx<TeamResponse?>(null);

  @override
  void onInit() {
    super.onInit();
    fetchTeamDetails();
  }

  Future<void> fetchTeamDetails() async {
    try {
      isLoading.value = true;
      // Get the team ID stored during login
      String? teamIdString = await storage.read(key: 'teamId');

      debugPrint('📤 Fetching team details for ID: $teamIdString');

      if (teamIdString != null && teamIdString.isNotEmpty) {
        final response = await _api.get<Map<String, dynamic>>(
          path: '/team/$teamIdString',
        );

        if (response != null) {
          debugPrint('📥 Team response: $response');

          // Handle response wrapper (if data is inside 'data' field)
          Map<String, dynamic> responseData = response;
          if (response.containsKey('data') &&
              response['data'] is Map<String, dynamic>) {
            responseData = response['data'];
          }

          final team = TeamResponse.fromJson(responseData);
          teamData.value = team;

          // Separate members by status
          approvedMembers.clear();
          pendingMembers.clear();

          for (var member in team.members) {
            if (member.status == 'approved') {
              approvedMembers.add(member);
            } else if (member.status == 'pending') {
              pendingMembers.add(member);
            }
          }

          debugPrint('✅ Loaded ${approvedMembers.length} approved members');
          debugPrint('✅ Loaded ${pendingMembers.length} pending members');
        } else {
          debugPrint('❌ Team response is null');
        }
      } else {
        debugPrint('❌ No team ID found in storage');
      }
    } catch (e, stack) {
      debugPrint('❌ Error fetching team details: $e\n$stack');
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    super.onClose();
  }
}
