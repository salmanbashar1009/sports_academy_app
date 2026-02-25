import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:convert';
import '../../../core/services/api_services/api_service.dart';
import '../../../core/urls/urls.dart';
import '../../../data/models/user_profile_model.dart';
import '../../../data/models/player_analytics_model.dart';
import '../../../data/models/fitness_test_result_model.dart';
import '../../../data/models/injury_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PlayerProfileController extends GetxController {
  final ApiService _api = ApiService();
  final Dio _dio = Dio();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  final userProfile = Rx<UserProfile?>(null);
  final playerAnalytics = Rx<PlayerAnalytics?>(null);
  final fitnessTestResults = Rx<FitnessTestResultResponse?>(null);
  final injuries = Rx<InjuryResponse?>(null);
  final isLoading = false.obs;
  final isLoadingAnalytics = false.obs;
  final isLoadingFitnessTests = false.obs;
  final isLoadingInjuries = false.obs;
  final errorMessage = ''.obs;
  final isAddingFitnessTest = false.obs;
  final isAddingInjury = false.obs;

  String playerId = '';

  @override
  void onInit() {
    super.onInit();
    // Extract playerId from route parameters
    playerId = Get.parameters['playerId'] ?? '';
    debugPrint('🔍 PlayerProfileController - playerId from route: "$playerId"');
  }

  Future<void> fetchUserProfile(String userId) async {
    if (userId.isEmpty) {
      debugPrint('⚠️ Cannot fetch profile: userId is empty');
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';

      debugPrint('📋 Fetching user profile for ID: $userId');

      // Use the helper from Urls if possible, or build path relative to baseUrl
      // Using relative path WITHOUT leading slash to ensure Dio appends to baseUrl properly
      final response = await _api.get<Map<String, dynamic>>(
        path: '/user/$userId',
      );

      if (response != null && response['data'] != null) {
        userProfile.value = UserProfile.fromJson(response['data']);
        debugPrint(
          '✅ User profile fetched successfully: ${userProfile.value?.firstName} ${userProfile.value?.lastName}',
        );

        // Fetch analytics, fitness tests, and injuries after profile is loaded
        await fetchPlayerAnalytics(userId);
        await fetchFitnessTestResults(userId);
        await fetchInjuries(userId);
      } else {
        errorMessage.value = 'Failed to fetch user profile';
        debugPrint('❌ No data received from API');
      }
    } catch (e) {
      // If we already have profile data, maybe just show a toast instead of blocking the whole page
      if (userProfile.value != null) {
        debugPrint('❌ Error refreshing profile: $e');
        // Optional: show a toast
      } else {
        errorMessage.value = 'Error fetching profile: $e';
        debugPrint('❌ Error fetching user profile: $e');
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// Fetch player analytics data
  Future<void> fetchPlayerAnalytics(String userId) async {
    try {
      isLoadingAnalytics.value = true;

      debugPrint('📊 Fetching player analytics for ID: $userId');

      // Get authorization token
      final token = await _storage.read(key: 'auth_token');
      if (token == null || token.isEmpty) {
        debugPrint('⚠️ No auth token available for analytics');
        return;
      }
      debugPrint('✅ Found auth token');

      // Get teamId from storage
      String? teamId = await _storage.read(key: 'teamId');

      if (teamId == null || teamId.isEmpty) {
        debugPrint('⚠️ teamId not found, trying myCreatedTeams...');
        String? myCreatedTeamsString = await _storage.read(
          key: 'myCreatedTeams',
        );
        if (myCreatedTeamsString != null && myCreatedTeamsString.isNotEmpty) {
          try {
            List<dynamic> teamIds = jsonDecode(myCreatedTeamsString);
            if (teamIds.isNotEmpty) {
              teamId = teamIds[0].toString();
              debugPrint('✅ Found teamId from myCreatedTeams: $teamId');
            }
          } catch (e) {
            debugPrint('❌ Error parsing myCreatedTeams: $e');
          }
        }
      }

      if (teamId == null || teamId.isEmpty) {
        debugPrint('❌ Team ID not found, cannot fetch analytics');
        return;
      }

      // CORRECT ENDPOINT: /analytics/team/{teamId}/player/{userId}/attendance
      final String url =
          '${Urls.baseUrl}/analytics/team/$teamId/player/$userId/attendance';
      debugPrint('🔗 Analytics URL: $url');

      final response = await _dio.get(
        url,
        options: Options(
          method: 'GET',
          headers: {'Authorization': token}, // ✅ SEND AUTHORIZATION TOKEN
          validateStatus: (status) => true,
        ),
      );

      debugPrint('📥 Analytics Response Status: ${response.statusCode}');
      debugPrint('📥 Response Data: ${response.data}');

      if (response.statusCode == 200) {
        final jsonData = response.data;

        if (jsonData is Map<String, dynamic>) {
          if (jsonData['success'] == true && jsonData['data'] is Map) {
            final playerData = jsonData['data'] as Map<String, dynamic>;

            debugPrint('✅ Found player attendance data');

            // Extract attendance rates
            final trainingRate =
                (playerData['sessionStats']?['training']?['attendanceRate']
                        as num?)
                    ?.toDouble() ??
                0.0;
            final matchRate =
                (playerData['matchStats']?['attendanceRate'] as num?)
                    ?.toDouble() ??
                0.0;
            final gymRate =
                (playerData['sessionStats']?['gym']?['attendanceRate'] as num?)
                    ?.toDouble() ??
                0.0;
            final personalRate =
                (playerData['sessionStats']?['personal']?['attendanceRate']
                        as num?)
                    ?.toDouble() ??
                0.0;

            // Create analytics object
            playerAnalytics.value = PlayerAnalytics(
              lastActive: DateTime.now().toIso8601String(),
              attendanceSummary: AttendanceSummary(
                player: PlayerInfo(
                  id: playerData['playerId'] ?? '',
                  firstName: playerData['firstName'] ?? '',
                  lastName: playerData['lastName'] ?? '',
                ),
                teamId: teamId,
                matchAttendance: Attendance(
                  total: playerData['matchStats']?['total'] ?? 0,
                  attended: playerData['matchStats']?['attended'] ?? 0,
                  missed:
                      (playerData['matchStats']?['total'] ?? 0) -
                      (playerData['matchStats']?['attended'] ?? 0),
                  percentage: matchRate,
                ),
                trainingAttendance: Attendance(
                  total: playerData['sessionStats']?['training']?['total'] ?? 0,
                  attended:
                      playerData['sessionStats']?['training']?['attended'] ?? 0,
                  missed:
                      (playerData['sessionStats']?['training']?['total'] ?? 0) -
                      (playerData['sessionStats']?['training']?['attended'] ??
                          0),
                  percentage: trainingRate,
                ),
                gymAttendance: Attendance(
                  total: playerData['sessionStats']?['gym']?['total'] ?? 0,
                  attended:
                      playerData['sessionStats']?['gym']?['attended'] ?? 0,
                  missed:
                      (playerData['sessionStats']?['gym']?['total'] ?? 0) -
                      (playerData['sessionStats']?['gym']?['attended'] ?? 0),
                  percentage: gymRate,
                ),
                recoveryAttendance: Attendance(
                  total: playerData['sessionStats']?['recovery']?['total'] ?? 0,
                  attended:
                      playerData['sessionStats']?['recovery']?['attended'] ?? 0,
                  missed:
                      (playerData['sessionStats']?['recovery']?['total'] ?? 0) -
                      (playerData['sessionStats']?['recovery']?['attended'] ??
                          0),
                  percentage:
                      (playerData['sessionStats']?['recovery']?['attendanceRate']
                              as num?)
                          ?.toDouble() ??
                      0.0,
                ),
                overallPercentage:
                    (playerData['overall']?['attendanceRate'] as num?)
                        ?.toDouble() ??
                    0.0,
              ),
              playerMatches: [],
              personalSessions: personalRate.toInt(),
            );

            debugPrint('✅ Player analytics created successfully');
            debugPrint(
              '📈 Match Attendance: ${playerAnalytics.value?.attendanceSummary.matchAttendance.displayPercentage}',
            );
            debugPrint(
              '📚 Training Attendance: ${playerAnalytics.value?.attendanceSummary.trainingAttendance.displayPercentage}',
            );
            debugPrint(
              '💪 Personal Sessions: ${playerAnalytics.value?.personalSessions}',
            );
          } else {
            debugPrint('❌ Analytics API returned invalid format');
            debugPrint(
              'Success: ${jsonData['success']}, Data type: ${jsonData['data'].runtimeType}',
            );
            debugPrint('Message: ${jsonData['message']}');
          }
        }
      } else {
        debugPrint('❌ Analytics API Error: ${response.statusCode}');
        debugPrint('Error: ${response.statusMessage}');
      }
    } catch (e, stackTrace) {
      debugPrint('❌ Error fetching player analytics: $e');
      debugPrint('StackTrace: $stackTrace');
    } finally {
      isLoadingAnalytics.value = false;
    }
  }

  /// Fetch fitness test results for a player
  Future<void> fetchFitnessTestResults(String userId) async {
    try {
      isLoadingFitnessTests.value = true;

      debugPrint('🏃 Fetching fitness test results for player: $userId');

      final String url = '${Urls.baseUrl}/fitness/$userId/fitness-tests';
      debugPrint('🔗 Fitness Tests URL: $url');

      // Get authorization token
      final token = await _storage.read(key: 'auth_token');
      if (token == null || token.isEmpty) {
        debugPrint('⚠️ No auth token available for fitness tests');
        return;
      }

      final response = await _dio.get(
        url,
        options: Options(
          method: 'GET',
          headers: {'Authorization': token},
          validateStatus: (status) => true, // Accept all status codes
        ),
      );

      debugPrint('📥 Fitness Tests Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final jsonData = response.data;

        if (jsonData is Map<String, dynamic>) {
          fitnessTestResults.value = FitnessTestResultResponse.fromJson(
            jsonData,
          );
          debugPrint('✅ Fitness test results fetched successfully');
          debugPrint(
            '📊 Total Disciplines: ${fitnessTestResults.value?.data.length}',
          );
          for (var discipline in fitnessTestResults.value?.data ?? []) {
            debugPrint(
              '   • ${discipline.discipline}: ${discipline.tests.length} tests',
            );
          }
        }
      } else {
        debugPrint('❌ Fitness Tests API Error: ${response.statusCode}');
        debugPrint('Error: ${response.statusMessage}');
        debugPrint('Response: ${response.data}');
      }
    } catch (e, stackTrace) {
      debugPrint('❌ Error fetching fitness test results: $e');
      debugPrint('StackTrace: $stackTrace');
      // Don't set errorMessage for fitness tests failure - it's optional data
    } finally {
      isLoadingFitnessTests.value = false;
    }
  }

  /// Fetch injuries for a player
  Future<void> fetchInjuries(String userId) async {
    try {
      isLoadingInjuries.value = true;

      debugPrint('🏥 Fetching injuries for player: $userId');

      final String url = '${Urls.baseUrl}/fitness/$userId/injuries';
      debugPrint('🔗 Injuries URL: $url');

      // Get authorization token
      final token = await _storage.read(key: 'auth_token');
      if (token == null || token.isEmpty) {
        debugPrint('⚠️ No auth token available for injuries');
        return;
      }

      final response = await _dio.get(
        url,
        options: Options(
          method: 'GET',
          headers: {'Authorization': token},
          validateStatus: (status) => true, // Accept all status codes
        ),
      );

      debugPrint('📥 Injuries Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final jsonData = response.data;

        if (jsonData is Map<String, dynamic>) {
          injuries.value = InjuryResponse.fromJson(jsonData);
          debugPrint('✅ Injuries fetched successfully');
          debugPrint('🏥 Total Injuries: ${injuries.value?.data.length}');
          for (var injury in injuries.value?.data ?? []) {
            debugPrint(
              '   • ${injury.injuryName}: Return ${injury.returnStatus}',
            );
          }
        }
      } else {
        debugPrint('❌ Injuries API Error: ${response.statusCode}');
        debugPrint('Error: ${response.statusMessage}');
        debugPrint('Response: ${response.data}');
      }
    } catch (e, stackTrace) {
      debugPrint('❌ Error fetching injuries: $e');
      debugPrint('StackTrace: $stackTrace');
      // Don't set errorMessage for injuries failure - it's optional data
    } finally {
      isLoadingInjuries.value = false;
    }
  }

  Future<bool> addFitnessTestResult({
    required String discipline,
    required String testName,
    required double score,
    required String date,
    required String note,
  }) async {
    try {
      isAddingFitnessTest.value = true;
      errorMessage.value = '';

      final String url = '${Urls.baseUrl}/fitness/$playerId/fitness-tests';
      debugPrint('📤 Adding fitness test result for player: $url');

      final Map<String, dynamic> data = {
        'discipline': discipline,
        'testName': testName,
        'score': score,
        'date': date,
        'note': note,
      };

      debugPrint('📊 Fitness Test Data: $data');

      // Get authorization token
      final token = await _storage.read(key: 'auth_token');
      if (token == null || token.isEmpty) {
        errorMessage.value = 'Authorization token not found.';
        return false;
      }

      final response = await _dio.post(
        url,
        data: data,
        options: Options(
          headers: {'Authorization': token},
          validateStatus: (status) => true,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint('✅ Fitness test result added successfully');
        await fetchFitnessTestResults(playerId);
        return true;
      } else {
        errorMessage.value = response.data?['message'] ?? 'Failed to add test';
        debugPrint('❌ API Error: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      debugPrint('❌ Exception adding test: $e');
      errorMessage.value = e.toString();
      return false;
    } finally {
      isAddingFitnessTest.value = false;
    }
  }

  Future<bool> addInjury({
    required String injuryName,
    required String date,
    required String returnDate,
    required String note,
  }) async {
    try {
      isAddingInjury.value = true;
      errorMessage.value = '';

      debugPrint('📤 Adding injury for player: $playerId');

      final Map<String, dynamic> data = {
        'injuryName': injuryName,
        'date': date,
        'returnDate': returnDate,
        'note': note,
      };

      debugPrint('📊 Injury Data: $data');

      // Get authorization token from secure storage
      final token = await _storage.read(key: 'auth_token');
      if (token == null || token.isEmpty) {
        errorMessage.value =
            'Authorization token not found. Please login again.';
        debugPrint('❌ Auth Error: ${errorMessage.value}');
        return false;
      }

      debugPrint('🔐 Using auth token: ${token.substring(0, 20)}...');

      // Use the correct API endpoint
      final String url = '${Urls.baseUrl}/fitness/$playerId/injuries';
      debugPrint('🔗 Injury URL: $url');

      final response = await _dio.post(
        url,
        data: data,
        options: Options(
          method: 'POST',
          contentType: Headers.jsonContentType,
          headers: {'Authorization': token},
          validateStatus: (status) => true, // Accept all status codes
        ),
      );

      debugPrint('📥 Injury Response Status: ${response.statusCode}');
      debugPrint('📥 Injury Response: ${response.data}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final jsonData = response.data;

        if (jsonData is Map<String, dynamic>) {
          if (jsonData['success'] == true) {
            debugPrint('✅ Injury added successfully');
            debugPrint('📋 Added Injury: ${jsonData['data']?['injuryName']}');

            // Refresh the profile to get updated data
            await fetchUserProfile(playerId);

            return true;
          } else {
            errorMessage.value = jsonData['message'] ?? 'Failed to add injury';
            debugPrint('❌ API Error: ${errorMessage.value}');
            return false;
          }
        } else {
          errorMessage.value = 'Invalid response format';
          debugPrint('❌ Invalid response format');
          return false;
        }
      } else {
        errorMessage.value =
            'Error ${response.statusCode}: ${response.statusMessage}';
        debugPrint('❌ HTTP Error: ${errorMessage.value}');
        debugPrint('Response: ${response.data}');
        return false;
      }
    } catch (e, stackTrace) {
      errorMessage.value = 'Error adding injury: $e';
      debugPrint('❌ Exception: $e');
      debugPrint('StackTrace: $stackTrace');
      return false;
    } finally {
      isAddingInjury.value = false;
    }
  }

  Future<bool> deleteInjury(String injuryId) async {
    try {
      debugPrint('📤 Deleting injury: $injuryId for player: $playerId');

      // Get authorization token from secure storage
      final token = await _storage.read(key: 'auth_token');
      if (token == null || token.isEmpty) {
        errorMessage.value =
            'Authorization token not found. Please login again.';
        debugPrint('❌ Auth Error: ${errorMessage.value}');
        return false;
      }

      debugPrint('🔐 Using auth token: ${token.substring(0, 20)}...');

      // Use the correct API endpoint
      final String url = '${Urls.baseUrl}/fitness/$playerId/injuries/$injuryId';
      debugPrint('🔗 Delete Injury URL: $url');

      final response = await _dio.delete(
        url,
        options: Options(
          headers: {'Authorization': token},
          validateStatus: (status) => true, // Accept all status codes
        ),
      );

      debugPrint('📥 Delete Response Status: ${response.statusCode}');
      debugPrint('📥 Delete Response: ${response.data}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        debugPrint('✅ Injury deleted successfully');
        // Refresh the injuries to get updated data
        await fetchInjuries(playerId);
        return true;
      } else {
        errorMessage.value = 'Failed to delete injury';
        debugPrint('❌ Delete Error: ${errorMessage.value}');
        return false;
      }
    } catch (e) {
      errorMessage.value = 'Error deleting injury: ${e.toString()}';
      debugPrint('❌ Exception: ${errorMessage.value}');
      return false;
    }
  }

  Future<bool> updateFitnessTestResult({
    required String testId,
    required String discipline,
    required String testName,
    required double score,
    required String date,
    required String note,
  }) async {
    try {
      isAddingFitnessTest.value = true;
      errorMessage.value = '';

      final String url = '${Urls.baseUrl}/fitness/fitness-tests/$testId';
      debugPrint('📤 Updating fitness test result: $url');

      final Map<String, dynamic> data = {
        'discipline': discipline,
        'testName': testName,
        'score': score,
        'date': date,
        'note': note,
      };

      final token = await _storage.read(key: 'auth_token');
      if (token == null || token.isEmpty) {
        errorMessage.value = 'Authorization token not found.';
        return false;
      }

      final response = await _dio.patch(
        url,
        data: data,
        options: Options(
          headers: {'Authorization': token},
          validateStatus: (status) => true,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint('✅ Fitness test result updated successfully');
        await fetchFitnessTestResults(playerId);
        return true;
      } else {
        errorMessage.value =
            response.data?['message'] ?? 'Failed to update test';
        debugPrint('❌ API Error: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      debugPrint('❌ Error updating fitness test: $e');
      errorMessage.value = e.toString();
      return false;
    } finally {
      isAddingFitnessTest.value = false;
    }
  }

  Future<bool> deleteFitnessTestResult(String testId) async {
    try {
      final String url = '${Urls.baseUrl}/fitness/fitness-tests/$testId';
      debugPrint('📤 Deleting fitness test: $url');

      final token = await _storage.read(key: 'auth_token');
      if (token == null || token.isEmpty) return false;

      final response = await _dio.delete(
        url,
        options: Options(
          headers: {'Authorization': token},
          validateStatus: (status) => true,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        debugPrint('✅ Fitness test deleted successfully');
        await fetchFitnessTestResults(playerId);
        return true;
      } else {
        return false;
      }
    } catch (e) {
      debugPrint('❌ Error deleting fitness test: $e');
      return false;
    }
  }
}
