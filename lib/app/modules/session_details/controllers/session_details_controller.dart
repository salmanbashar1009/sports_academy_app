import 'package:get/get.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:bikelog_strive_app/app/core/urls/urls.dart';
import 'package:bikelog_strive_app/app/core/services/storage_service/storage_service.dart';

class SessionDetailsController extends GetxController {
  // Session details data
  final sessionData = <String, dynamic>{}.obs;
  final isLoading = false.obs;
  final error = Rx<String?>(null);

  // Attendance data
  final attendanceList = <Map<String, dynamic>>[].obs;

  // API Configuration
  final String apiBaseUrl = Urls.baseUrl;
  final StorageService storageService = StorageService();

  late Dio dio;

  @override
  void onInit() {
    super.onInit();
    _initDio();

    // Get sessionId from arguments if available
    final args = Get.arguments;
    debugPrint('[SessionDetailsAPI] onInit - Arguments received: $args');

    String? sessionId;

    if (args != null && args['sessionId'] != null) {
      sessionId = args['sessionId'];
      debugPrint(
        '[SessionDetailsAPI] SessionId found from arguments: $sessionId',
      );
    } else {
      // For testing: use hardcoded sessionId from API example
      sessionId = '6979f4b06ecbc9da7d264c1d';
      debugPrint(
        '[SessionDetailsAPI] No sessionId in arguments, using test sessionId: $sessionId',
      );
    }

    if (sessionId != null && sessionId.isNotEmpty) {
      loadSessionDetails(sessionId);
    } else {
      debugPrint(
        '[SessionDetailsAPI] SessionId is null or empty, loading sample data',
      );
      loadSampleData();
    }
  }

  void _initDio() {
    dio = Dio();
    final authToken = storageService.authToken;
    if (authToken != null) {
      dio.options.headers['Authorization'] = authToken;
    }
  }

  Future<void> loadSessionDetails(String sessionId) async {
    try {
      isLoading.value = true;
      error.value = null;

      final authToken = storageService.authToken;
      debugPrint('[SessionDetailsAPI] ========== API CALL START ==========');
      debugPrint('[SessionDetailsAPI] Fetching session: $sessionId');
      debugPrint('[SessionDetailsAPI] URL: $apiBaseUrl/sessions/$sessionId');
      if (authToken != null) {
        debugPrint(
          '[SessionDetailsAPI] Auth Token: ${authToken.substring(0, 50)}...',
        );
      } else {
        debugPrint('[SessionDetailsAPI] Auth Token: Not available');
      }

      final response = await dio.get('$apiBaseUrl/sessions/$sessionId');

      debugPrint('[SessionDetailsAPI] Status Code: ${response.statusCode}');
      debugPrint('[SessionDetailsAPI] Response Data: ${response.data}');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          if (data['success'] == true && data['data'] != null) {
            debugPrint('[SessionDetailsAPI] ✅ SUCCESS - Loading real API data');
            updateSessionData(data['data']);
            debugPrint(
              '[SessionDetailsAPI] ========== API CALL SUCCESS ==========',
            );
          } else {
            error.value = data['message'] ?? 'Failed to load session details';
            debugPrint('[SessionDetailsAPI] ❌ API Error: ${error.value}');
            loadSampleData();
          }
        }
      } else {
        error.value =
            response.statusMessage ??
            'Failed to load session details (Status: ${response.statusCode})';
        debugPrint('[SessionDetailsAPI] ❌ Error Status: ${error.value}');
        loadSampleData();
      }
    } catch (e) {
      error.value = 'Exception: ${e.toString()}';
      debugPrint('[SessionDetailsAPI] ❌ EXCEPTION: ${e.toString()}');
      debugPrint('[SessionDetailsAPI] Exception Type: ${e.runtimeType}');
      if (e is DioException) {
        debugPrint('[SessionDetailsAPI] DioException - Message: ${e.message}');
        debugPrint(
          '[SessionDetailsAPI] DioException - Response: ${e.response}',
        );
        debugPrint('[SessionDetailsAPI] DioException - Error: ${e.error}');
      }
      debugPrint('[SessionDetailsAPI] Loading sample data as fallback');
      // On error, load sample data for testing
      loadSampleData();
    } finally {
      isLoading.value = false;
      debugPrint('[SessionDetailsAPI] ========== API CALL END ==========');
    }
  }

  void loadSampleData() {
    debugPrint('[SessionDetailsAPI] Loading sample/dummy data for testing');
    final sampleData = {
      "_id": "697ef4beb5cb8c291d1d3ad9",
      "teamId": "697d96c5a8989c44a08b3787",
      "creatorId": "697d96c5a8989c44a08b3785",
      "type": "training",
      "datetime": "2026-02-02T03:40:00.000Z",
      "durationInMinutes": 20,
      "intensity": "medium",
      "location": {"lat": 40.7128, "lng": 120.456},
      "locationName": "baddha",
      "note": "hola hahaha",
      "isReminder": true,
      "isRepeat": true,
      "repeatDates": [
        "2026-02-09T03:40:00.000Z",
        "2026-02-13T03:40:00.000Z",
        "2026-02-15T03:40:00.000Z",
      ],
      "media": [],
      "createdAt": "2026-02-01T06:37:50.218Z",
      "updatedAt": "2026-02-01T06:37:50.218Z",
      "__v": 0,
      "attendance": [
        {
          "_id": "697ef4beb5cb8c291d1d3adb",
          "sessionId": "697ef4beb5cb8c291d1d3ad9",
          "teamId": "697d96c5a8989c44a08b3787",
          "playerId": {
            "_id": "697d97b9a8989c44a08b3798",
            "firstName": "Player 01",
            "lastName": "one",
          },
          "isAttending": null,
          "absenceReason": null,
          "__v": 0,
          "createdAt": "2026-02-01T06:37:50.304Z",
          "updatedAt": "2026-02-01T06:37:50.304Z",
        },
        {
          "_id": "697ef4beb5cb8c291d1d3adc",
          "sessionId": "697ef4beb5cb8c291d1d3ad9",
          "teamId": "697d96c5a8989c44a08b3787",
          "playerId": {
            "_id": "697d97c2a8989c44a08b379f",
            "firstName": "Player 02",
            "lastName": "one",
          },
          "isAttending": null,
          "absenceReason": null,
          "__v": 0,
          "createdAt": "2026-02-01T06:37:50.304Z",
          "updatedAt": "2026-02-01T06:37:50.304Z",
        },
        {
          "_id": "697ef4beb5cb8c291d1d3add",
          "sessionId": "697ef4beb5cb8c291d1d3ad9",
          "teamId": "697d96c5a8989c44a08b3787",
          "playerId": {
            "_id": "697d97cba8989c44a08b37a6",
            "firstName": "Player 03",
            "lastName": "one",
          },
          "isAttending": null,
          "absenceReason": null,
          "__v": 0,
          "createdAt": "2026-02-01T06:37:50.304Z",
          "updatedAt": "2026-02-01T06:37:50.304Z",
        },
      ],
    };

    updateSessionData(sampleData);
    isLoading.value = false;
  }

  void updateSessionData(Map<String, dynamic> data) {
    sessionData.value = data;
    if (data['attendance'] != null) {
      attendanceList.value = List<Map<String, dynamic>>.from(
        data['attendance'],
      );
    }
  }

  String getSessionTypeLabel() {
    final type = sessionData['type'] ?? '';
    switch (type.toString().toLowerCase()) {
      case 'training':
        return 'Training';
      case 'match':
        return 'Match';
      case 'recovery':
        return 'Recovery';
      case 'gym':
        return 'Gym';
      default:
        return type.toString();
    }
  }

  String getSessionTypeWithRecovery() {
    final type = getSessionTypeLabel();
    return '$type Details';
  }

  bool isTrainingSession() {
    final type = sessionData['type'] ?? '';
    return type.toString().toLowerCase() == 'training';
  }

  Future<void> deleteSession(String sessionId) async {
    try {
      isLoading.value = true;
      error.value = null;

      debugPrint(
        '[SessionDetailsAPI] ========== DELETE SESSION START ==========',
      );
      debugPrint('[SessionDetailsAPI] Deleting session: $sessionId');
      debugPrint('[SessionDetailsAPI] URL: $apiBaseUrl/sessions/$sessionId');

      final response = await dio.delete('$apiBaseUrl/sessions/$sessionId');

      debugPrint('[SessionDetailsAPI] Status Code: ${response.statusCode}');
      debugPrint('[SessionDetailsAPI] Response Data: ${response.data}');

      if (response.statusCode == 200) {
        debugPrint('[SessionDetailsAPI] ✅ Session deleted successfully');
        Get.snackbar(
          'Success',
          'Session deleted successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        // Go back and refresh
        await Future.delayed(const Duration(milliseconds: 500));
        Get.back(result: true); // Return true to indicate refresh needed
      } else {
        error.value = 'Failed to delete session';
        debugPrint(
          '[SessionDetailsAPI] ❌ Delete failed: ${response.statusCode}',
        );
        Get.snackbar(
          'Error',
          'Failed to delete session',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      error.value = 'Exception: ${e.toString()}';
      debugPrint('[SessionDetailsAPI] ❌ EXCEPTION: ${e.toString()}');
      if (e is DioException) {
        debugPrint('[SessionDetailsAPI] DioException - Message: ${e.message}');
        debugPrint(
          '[SessionDetailsAPI] DioException - Response: ${e.response}',
        );
      }
      Get.snackbar(
        'Error',
        'Failed to delete session: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
      debugPrint(
        '[SessionDetailsAPI] ========== DELETE SESSION END ==========',
      );
    }
  }
}
