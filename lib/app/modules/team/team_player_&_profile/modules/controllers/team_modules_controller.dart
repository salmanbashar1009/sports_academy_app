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
  var teamMembers = <TeamMember>[].obs;
  var pendingMembers = <PendingMember>[].obs;

  final count = 0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchTeamDetails();
  }

  Future<void> fetchTeamDetails() async {
    try {
      isLoading.value = true;
      // Get the team ID stored during login
      String? teamId = await storage.read(key: "myCreatedTeams");
      
      debugPrint("Fetching team details for ID: $teamId");

      if (teamId != null && teamId.isNotEmpty) {
        final response = await _api.get<Map<String, dynamic>>(
           path: "/team/$teamId", 
        );
        
        // Print full response
        if (response != null) {
           log("Full Team Details Response: ${jsonEncode(response)}");

           // Handle response wrapper (if data is inside 'data' field)
           Map<String, dynamic> responseData = response;
           if (response.containsKey('data') && response['data'] is Map<String, dynamic>) {
             responseData = response['data'];
             log("Extracting data from wrapper...");
           }

           final teamResponse = TeamResponse.fromJson(responseData);
           teamMembers.assignAll(teamResponse.teamMembers);
           pendingMembers.assignAll(teamResponse.pendingMembers);
           
           if (teamMembers.isEmpty) {
             debugPrint("Team members list is empty after parsing.");
           } else {
             debugPrint("Successfully parsed ${teamMembers.length} team members.");
           }
            if (pendingMembers.isEmpty) {
             debugPrint("Pending members list is empty after parsing.");
           } else {
             debugPrint("Successfully parsed ${pendingMembers.length} pending members.");
           }

        } else {
           debugPrint("Team Details Response is null");
        }
      } else {
        debugPrint("No team ID found in storage.");
      }
    } catch (e) {
      debugPrint("Error fetching team details: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateMemberAction(String memberId, String action, String role) async {
    try {
      String? teamId = await storage.read(key: "myCreatedTeams");
       if (teamId == null || teamId.isEmpty) {
        debugPrint("Team ID not found");
        return;
       }

      final url = "/team/$teamId/$memberId";
      final body = {
        "action": action, 
        "targetsRole": role
      };
      
      log("Hitting API: PATCH $url with body $body");

      final response = await _api.patch<Map<String, dynamic>>(
        path: url,
        data: body
      );

      log("API Response: $response");
      
      // Refresh list to show updated status
      fetchTeamDetails();

    } catch (e) {
      log("Error updating member: $e");
    }
  }

  void increment() => count.value++;
}
