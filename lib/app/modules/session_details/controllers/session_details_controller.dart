import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

import '../../../core/services/api_services/api_service.dart';
import '../../../core/utils/utils.dart';
import '../../../data/models/session_details/attendee_model.dart';
import '../../../data/models/session_details/media_item_model.dart';
import '../../../routes/app_pages.dart';

class SessionDetailsController extends GetxController {
  // Session data
  var sessionId = ''.obs;
  var sessionType = ''.obs;
  var isLoading = true.obs;
  var isPlayerView =
      false.obs; // Flag to determine if viewing from player perspective

  // Match session specific data
  var opponentTeamName = ''.obs;
  var competition = ''.obs;
  var sport = ''.obs;
  var teamName = ''.obs;
  var dateTime = Rx<DateTime?>(null);
  var locationName = ''.obs;
  var note = ''.obs;
  var formation = ''.obs;
  var formationNote = ''.obs;
  var matchResult = ''.obs;

  // Location data
  var latitude = 0.0.obs;
  var longitude = 0.0.obs;

  // Lists
  final attendees = <Attendee>[].obs;
  final mediaItems = <MediaItem>[].obs;
  final mainPlayers = [].obs;
  final reservePlayers = [].obs;
  final lineUp = [].obs;

  final storage = const FlutterSecureStorage();
  final ApiService _api = ApiService();

  @override
  void onInit() {
    super.onInit();

    // Get arguments from navigation
    if (Get.arguments != null) {
      sessionId.value = Get.arguments['sessionId'] ?? '';
      sessionType.value = Get.arguments['sessionType'] ?? '';
      isPlayerView.value = Get.arguments['isPlayerView'] ?? false;

      debugPrint('📝 Session ID: ${sessionId.value}');
      debugPrint('📝 Session Type: ${sessionType.value}');
      debugPrint('📝 Is Player View: ${isPlayerView.value}');

      // Fetch session details based on type
      if (sessionType.value == 'Match') {
        fetchMatchSessionDetails();
      } else if (sessionType.value == 'GYM') {
        fetchGymSessionDetails();
      } else if (sessionType.value == 'Recovery') {
        fetchRecoverySessionDetails();
      } else if (sessionType.value == 'Training') {
        fetchTrainingSessionDetails();
      }
    } else {
      loadDummyData(); // Fallback to dummy data
    }
  }

  /// =====================
  /// FETCH MATCH SESSION DETAILS
  /// =====================
  Future<void> fetchMatchSessionDetails() async {
    try {
      isLoading.value = true;

      debugPrint('🏟️ Fetching match session details: ${sessionId.value}');

      final response = await _api.get<Map<String, dynamic>>(
        path: '/matchSession/${sessionId.value}',
      );

      debugPrint('📥 Match Session Details Response: $response');

      if (response != null && response['success'] == true) {
        final data = response['data'];

        // Parse basic info
        opponentTeamName.value = data['opponentTeamName'] ?? '';
        competition.value = data['competition'] ?? '';
        sport.value = data['sport'] ?? '';
        note.value = data['note'] ?? '';
        formation.value = data['formation'] ?? '';
        formationNote.value = data['formationNote'] ?? '';
        matchResult.value = data['matchResult'] ?? '';

        // Parse team info
        if (data['teamId'] != null && data['teamId'] is Map) {
          teamName.value = data['teamId']['teamName'] ?? '';
        }

        // Parse location
        locationName.value = data['locationName'] ?? '';
        if (data['location'] != null) {
          latitude.value = data['location']['lat']?.toDouble() ?? 0.0;
          longitude.value = data['location']['lng']?.toDouble() ?? 0.0;
        }

        // Parse dateTime
        if (data['dateTime'] != null) {
          dateTime.value = DateTime.parse(data['dateTime']);
        }

        // Parse main players
        if (data['mainPlayers'] != null && data['mainPlayers'] is List) {
          mainPlayers.assignAll(data['mainPlayers']);
        }

        // Parse reserve players
        if (data['reservePlayers'] != null && data['reservePlayers'] is List) {
          reservePlayers.assignAll(data['reservePlayers']);
        }

        // Parse lineup
        if (data['lineUp'] != null && data['lineUp'] is List) {
          lineUp.assignAll(data['lineUp']);
        }

        // Parse attendance details
        if (data['attendanceDetails'] != null &&
            data['attendanceDetails'] is List) {
          attendees.clear();
          for (var attendee in data['attendanceDetails']) {
            if (attendee['playerId'] != null) {
              final player = attendee['playerId'];
              final firstName = player['firstName'] ?? '';
              final lastName = player['lastName'] ?? '';
              final name = '$firstName $lastName'.trim();

              // Validate imageUrl - if invalid, use empty string
              final rawImageUrl = player['imageUrl'] ?? '';
              final imageUrl = Utils.isValidImageUrl(rawImageUrl)
                  ? rawImageUrl
                  : '';

              final isAttending = attendee['isAttending'] ?? false;

              attendees.add(
                Attendee(
                  name: name,
                  imageUrl: imageUrl,
                  status: isAttending
                      ? AttendeeStatus.confirmed
                      : AttendeeStatus.declined,
                ),
              );
            }
          }
        }

        // Parse media
        if (data['media'] != null && data['media'] is List) {
          mediaItems.clear();
          int index = 0;
          for (var mediaUrl in data['media']) {
            mediaItems.add(
              MediaItem(
                id: '${index++}',
                imageUrl: mediaUrl.toString(),
                title: 'Match Media',
                uploadedAt: DateTime.now(),
              ),
            );
          }
        }

        debugPrint('✅ Match session details loaded successfully');
      }
    } catch (e) {
      debugPrint('❌ Error fetching match session details: $e');
      Get.snackbar(
        'Error',
        'Failed to load session details',
        backgroundColor: Colors.red.shade100,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// =====================
  /// FETCH GYM SESSION DETAILS
  /// =====================
  Future<void> fetchGymSessionDetails() async {
    try {
      isLoading.value = true;

      // Get teamId from secure storage
      final teamId = await storage.read(key: 'teamId');

      if (teamId == null) {
        debugPrint('❌ Team ID not found');
        isLoading.value = false;
        return;
      }

      debugPrint('🏋️ Fetching gym session details for team: $teamId');

      // GYM uses byTeamId endpoint, not session ID
      final response = await _api.get<Map<String, dynamic>>(
        path: '/gymSession/byTeamId/$teamId',
      );

      debugPrint('📥 GYM Session Details Response: $response');

      if (response != null && response['success'] == true) {
        // Parse response - could be array or single object
        final data = response['data'];
        final sessionData = data is List && data.isNotEmpty
            ? data.firstWhere(
                (s) => s['_id'] == sessionId.value,
                orElse: () => data[0],
              )
            : data;

        // Parse basic info
        locationName.value = sessionData['locationName'] ?? '';
        note.value = sessionData['note'] ?? '';

        // Parse location
        if (sessionData['location'] != null) {
          latitude.value = sessionData['location']['lat']?.toDouble() ?? 0.0;
          longitude.value = sessionData['location']['lng']?.toDouble() ?? 0.0;
        }

        // Parse dateTime
        if (sessionData['dateTime'] != null) {
          dateTime.value = DateTime.parse(sessionData['dateTime']);
        }

        // Parse media
        if (sessionData['media'] != null && sessionData['media'] is List) {
          mediaItems.clear();
          int index = 0;
          for (var mediaUrl in sessionData['media']) {
            mediaItems.add(
              MediaItem(
                id: '${index++}',
                imageUrl: mediaUrl.toString(),
                title: 'GYM Media',
                uploadedAt: DateTime.now(),
              ),
            );
          }
        }

        debugPrint('✅ Gym session details loaded');
      }
    } catch (e) {
      debugPrint('❌ Error fetching gym session details: $e');
      Get.snackbar(
        'Error',
        'Failed to load GYM session details',
        backgroundColor: Colors.red.shade100,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// =====================
  /// FETCH RECOVERY SESSION DETAILS
  /// =====================
  Future<void> fetchRecoverySessionDetails() async {
    try {
      isLoading.value = true;

      debugPrint('🏥 Fetching recovery session details: ${sessionId.value}');

      final response = await _api.get<Map<String, dynamic>>(
        path: '/recoverySession/${sessionId.value}',
      );

      debugPrint('📥 Recovery Session Details Response: $response');

      if (response != null && response['success'] == true) {
        final data = response['data'];

        // Parse basic info
        locationName.value = data['locationName'] ?? '';
        note.value = data['note'] ?? '';

        // Parse location
        if (data['location'] != null) {
          latitude.value = data['location']['lat']?.toDouble() ?? 0.0;
          longitude.value = data['location']['lng']?.toDouble() ?? 0.0;
        }

        // Parse dateTime
        if (data['dateTime'] != null) {
          dateTime.value = DateTime.parse(data['dateTime']);
        }

        // Parse media
        if (data['media'] != null && data['media'] is List) {
          mediaItems.clear();
          int index = 0;
          for (var mediaUrl in data['media']) {
            mediaItems.add(
              MediaItem(
                id: '${index++}',
                imageUrl: mediaUrl.toString(),
                title: 'Recovery Media',
                uploadedAt: DateTime.now(),
              ),
            );
          }
        }

        debugPrint('✅ Recovery session details loaded');
      }
    } catch (e) {
      debugPrint('❌ Error fetching recovery session details: $e');
      Get.snackbar(
        'Error',
        'Failed to load recovery session details',
        backgroundColor: Colors.red.shade100,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// =====================
  /// FETCH TRAINING SESSION DETAILS
  /// =====================
  Future<void> fetchTrainingSessionDetails() async {
    try {
      isLoading.value = true;

      // Get teamId from secure storage
      final teamId = await storage.read(key: 'teamId');

      if (teamId == null) {
        debugPrint('❌ Team ID not found');
        isLoading.value = false;
        return;
      }

      debugPrint('🏃 Fetching training session details for team: $teamId');

      // Training uses /team/{teamId} endpoint
      final response = await _api.get<Map<String, dynamic>>(
        path: '/trainingSession/team/$teamId',
      );

      debugPrint('📥 Training Session Details Response: $response');

      if (response != null && response['success'] == true) {
        // Parse response - could be array or single object
        final data = response['data'];
        final sessionData = data is List && data.isNotEmpty
            ? data.firstWhere(
                (s) => s['_id'] == sessionId.value,
                orElse: () => data[0],
              )
            : data;

        // Parse basic info
        locationName.value = sessionData['locationName'] ?? '';
        note.value = sessionData['note'] ?? '';

        // Parse location
        if (sessionData['location'] != null) {
          latitude.value = sessionData['location']['lat']?.toDouble() ?? 0.0;
          longitude.value = sessionData['location']['lng']?.toDouble() ?? 0.0;
        }

        // Parse dateTime
        if (sessionData['dateTime'] != null) {
          dateTime.value = DateTime.parse(sessionData['dateTime']);
        }

        // Parse media
        if (sessionData['media'] != null && sessionData['media'] is List) {
          mediaItems.clear();
          int index = 0;
          for (var mediaUrl in sessionData['media']) {
            mediaItems.add(
              MediaItem(
                id: '${index++}',
                imageUrl: mediaUrl.toString(),
                title: 'Training Media',
                uploadedAt: DateTime.now(),
              ),
            );
          }
        }

        debugPrint('✅ Training session details loaded');
      }
    } catch (e) {
      debugPrint('❌ Error fetching training session details: $e');
      Get.snackbar(
        'Error',
        'Failed to load training session details',
        backgroundColor: Colors.red.shade100,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// =====================
  /// FALLBACK: LOAD DUMMY DATA
  /// =====================
  void loadDummyData() {
    loadAttendees();
    loadMediaItems();
    isLoading.value = false;
  }

  void loadAttendees() {
    attendees.value = [
      Attendee(
        name: 'A. Smith',
        imageUrl: 'https://i.pravatar.cc/150?img=1',
        status: AttendeeStatus.confirmed,
      ),
      Attendee(
        name: 'J. Lee',
        imageUrl: 'https://i.pravatar.cc/150?img=12',
        status: AttendeeStatus.confirmed,
      ),
      Attendee(
        name: 'M. Khan',
        imageUrl: 'https://i.pravatar.cc/150?img=13',
        status: AttendeeStatus.confirmed,
      ),
      Attendee(
        name: 'S. Chen',
        imageUrl: 'https://i.pravatar.cc/150?img=5',
        status: AttendeeStatus.confirmed,
      ),
      Attendee(
        name: 'S. Chen',
        imageUrl: 'https://i.pravatar.cc/150?img=9',
        status: AttendeeStatus.pending,
      ),
      Attendee(
        name: 'A. Smith',
        imageUrl: 'https://i.pravatar.cc/150?img=10',
        status: AttendeeStatus.pending,
      ),
      Attendee(
        name: 'A. Smith',
        imageUrl: 'https://i.pravatar.cc/150?img=2',
        status: AttendeeStatus.declined,
      ),
      Attendee(
        name: 'A. Smith',
        imageUrl: 'https://i.pravatar.cc/150?img=16',
        status: AttendeeStatus.declined,
      ),
    ];
  }

  void viewAllAttendees() {
    Get.toNamed(Routes.ATTENDEES_DETAILS);
  }

  int get confirmedCount =>
      attendees.where((a) => a.status == AttendeeStatus.confirmed).length;

  int get pendingCount =>
      attendees.where((a) => a.status == AttendeeStatus.pending).length;

  int get declinedCount =>
      attendees.where((a) => a.status == AttendeeStatus.declined).length;

  /// session details image section
  void loadMediaItems() {
    // Dummy data with placeholder images
    mediaItems.value = [
      MediaItem(
        id: '1',
        imageUrl:
            'https://images.unsplash.com/photo-1579952363873-27f3bade9f55?w=400',
        title: 'Soccer Match',
        uploadedAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      MediaItem(
        id: '2',
        imageUrl:
            'https://images.unsplash.com/photo-1517927033932-b3d18e61fb3a?w=400',
        title: 'Training Session',
        uploadedAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
      MediaItem(
        id: '3',
        imageUrl:
            'https://images.unsplash.com/photo-1461896836934-ffe607ba8211?w=400',
        title: 'Track & Field',
        uploadedAt: DateTime.now().subtract(const Duration(days: 7)),
      ),
      MediaItem(
        id: '4',
        imageUrl:
            'https://images.unsplash.com/photo-1574629810360-7efbbe195018?w=400',
        title: 'Team Discussion',
        uploadedAt: DateTime.now().subtract(const Duration(days: 10)),
      ),
    ];
  }

  void addMediaItem(MediaItem item) {
    mediaItems.insert(0, item);
  }

  void removeMediaItem(String id) {
    mediaItems.removeWhere((item) => item.id == id);
  }

  void shareMedia() {
    Get.snackbar(
      'Share',
      'Media shared successfully!',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  /// Map location controller
}
