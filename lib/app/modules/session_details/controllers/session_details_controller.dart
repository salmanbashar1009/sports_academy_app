import 'package:get/get.dart';
import 'package:dio/dio.dart';

class SessionDetailsController extends GetxController {
  // Session details data
  final sessionData = <String, dynamic>{}.obs;
  final isLoading = false.obs;
  final error = Rx<String?>(null);

  // Attendance data
  final attendanceList = <Map<String, dynamic>>[].obs;

  // API Configuration
  final String apiBaseUrl = 'http://76.13.22.47:5000/api/v1';
  final String authToken =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VySWQiOiI2OTdkOTZjNWE4OTg5YzQ0YTA4YjM3ODUiLCJlbWFpbCI6InRlc3RhZG1pbjJAZ21haWwuY29tIiwicm9sZSI6ImFkbWluIiwiaWF0IjoxNzcwMDk1MzcxLCJleHAiOjE3NzA3MDAxNzF9.cIUtPhS8_wagR5fTU_fCyxfi4Fklpedt4NoM5344cY8';

  late Dio dio;

  @override
  void onInit() {
    super.onInit();
    _initDio();
    
    // Get sessionId from arguments if available
    final args = Get.arguments;
    if (args != null && args['sessionId'] != null) {
      loadSessionDetails(args['sessionId']);
    } else {
      // Load sample data for UI testing if no sessionId
      loadSampleData();
    }
  }

  void _initDio() {
    dio = Dio();
    dio.options.headers['Authorization'] = authToken;
  }

  Future<void> loadSessionDetails(String sessionId) async {
    try {
      isLoading.value = true;
      error.value = null;

      final response = await dio.get(
        '$apiBaseUrl/sessions/$sessionId',
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          if (data['success'] == true && data['data'] != null) {
            updateSessionData(data['data']);
          } else {
            error.value = data['message'] ?? 'Failed to load session details';
          }
        }
      } else {
        error.value = response.statusMessage ?? 'Failed to load session details';
      }
    } catch (e) {
      error.value = 'Error: ${e.toString()}';
      // On error, load sample data for testing
      loadSampleData();
    } finally {
      isLoading.value = false;
    }
  }

  void loadSampleData() {
    final sampleData = {
      "_id": "697ef4beb5cb8c291d1d3ad9",
      "teamId": "697d96c5a8989c44a08b3787",
      "creatorId": "697d96c5a8989c44a08b3785",
      "type": "training",
      "datetime": "2026-02-02T03:40:00.000Z",
      "durationInMinutes": 20,
      "intensity": "medium",
      "location": {
        "lat": 40.7128,
        "lng": 120.456
      },
      "locationName": "baddha",
      "note": "hola hahaha",
      "isReminder": true,
      "isRepeat": true,
      "repeatDates": [
        "2026-02-09T03:40:00.000Z",
        "2026-02-13T03:40:00.000Z",
        "2026-02-15T03:40:00.000Z"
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
            "lastName": "one"
          },
          "isAttending": null,
          "absenceReason": null,
          "__v": 0,
          "createdAt": "2026-02-01T06:37:50.304Z",
          "updatedAt": "2026-02-01T06:37:50.304Z"
        },
        {
          "_id": "697ef4beb5cb8c291d1d3adc",
          "sessionId": "697ef4beb5cb8c291d1d3ad9",
          "teamId": "697d96c5a8989c44a08b3787",
          "playerId": {
            "_id": "697d97c2a8989c44a08b379f",
            "firstName": "Player 02",
            "lastName": "one"
          },
          "isAttending": null,
          "absenceReason": null,
          "__v": 0,
          "createdAt": "2026-02-01T06:37:50.304Z",
          "updatedAt": "2026-02-01T06:37:50.304Z"
        },
        {
          "_id": "697ef4beb5cb8c291d1d3add",
          "sessionId": "697ef4beb5cb8c291d1d3ad9",
          "teamId": "697d96c5a8989c44a08b3787",
          "playerId": {
            "_id": "697d97cba8989c44a08b37a6",
            "firstName": "Player 03",
            "lastName": "one"
          },
          "isAttending": null,
          "absenceReason": null,
          "__v": 0,
          "createdAt": "2026-02-01T06:37:50.304Z",
          "updatedAt": "2026-02-01T06:37:50.304Z"
        }
      ]
    };

    updateSessionData(sampleData);
    isLoading.value = false;
  }

  void updateSessionData(Map<String, dynamic> data) {
    sessionData.value = data;
    if (data['attendance'] != null) {
      attendanceList.value = List<Map<String, dynamic>>.from(data['attendance']);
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
    if (type == 'Training') {
      return 'Training/Recovery';
    }
    return type;
  }
}

