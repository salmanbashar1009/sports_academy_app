import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_services/api_service.dart';

class SessionDetailsController extends GetxController {
  final ApiService _api = ApiService();
  final storage = const FlutterSecureStorage();

  // Session details
  final sessionData = Rxn<Map<String, dynamic>>();
  final sessionEndpoint =
      'matchSession'.obs; // matchSession, gymSession, recoverySession
  final isLoading = false.obs;

  // Attendance
  final isAttending = Rxn<bool>();
  final absenceReason = ''.obs;
  final absenceReasonController = TextEditingController();
  final isSessionCompleted = false.obs;
  final isAttendanceSubmitted = false.obs;

  // Player info
  final playerId = ''.obs;
  final playerName = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _loadPlayerInfo();
  }

  Future<void> _loadPlayerInfo() async {
    try {
      final userId = await storage.read(key: 'userId');
      if (userId != null) {
        playerId.value = userId;
        debugPrint('📋 Player ID: $userId');
      }
    } catch (e) {
      debugPrint('❌ Error loading player info: $e');
    }
  }

  /// Fetch session details - tries match, gym, then recovery endpoints
  Future<void> fetchSessionDetails(String sessionId) async {
    try {
      isLoading.value = true;
      debugPrint('📥 Fetching session details for ID: "$sessionId"');

      if (sessionId.isEmpty) {
        debugPrint('❌ Session ID is empty!');
        Get.snackbar('Error', 'Invalid session ID');
        return;
      }

      Map<String, dynamic>? response;

      // Try match session first
      try {
        debugPrint('🔍 Trying /matchSession/$sessionId');
        response = await _api.get<Map<String, dynamic>>(
          path: '/matchSession/$sessionId',
        );
        sessionEndpoint.value = 'matchSession';
        debugPrint('✅ Fetched as match session');
      } catch (e) {
        debugPrint('⚠️ Match session failed: $e');
        debugPrint('⚠️ Trying gym session...');

        // Try gym session
        try {
          debugPrint('🔍 Trying /gymSession/$sessionId');
          response = await _api.get<Map<String, dynamic>>(
            path: '/gymSession/$sessionId',
          );
          sessionEndpoint.value = 'gymSession';
          debugPrint('✅ Fetched as gym session');
        } catch (e2) {
          debugPrint('⚠️ Gym session failed: $e2');
          debugPrint('⚠️ Trying recovery session...');

          // Try recovery session
          try {
            debugPrint('🔍 Trying /recoverySession/$sessionId');
            response = await _api.get<Map<String, dynamic>>(
              path: '/recoverySession/$sessionId',
            );
            sessionEndpoint.value = 'recoverySession';
            debugPrint('✅ Fetched as recovery session');
          } catch (e3) {
            debugPrint('❌ All endpoints failed. Last error: $e3');
            Get.snackbar(
              'Error',
              'Session not found or you don\'t have access',
            );
            return;
          }
        }
      }

      if (response != null) {
        // Extract session data - handle both wrapped and unwrapped responses
        final data = response['data'] ?? response;
        sessionData.value = data is Map<String, dynamic> ? data : response;

        // Log all available fields
        debugPrint('📊 All API Response Fields:');
        if (sessionData.value != null) {
          (sessionData.value as Map).forEach((key, value) {
            debugPrint('  - $key: $value');
          });
        }

        // Check if session is completed
        _updateSessionCompletionStatus();

        // Load player's attendance status
        _loadPlayerAttendanceStatus();

        debugPrint('✅ Session details loaded successfully');
      } else {
        debugPrint('❌ Response is null');
        Get.snackbar('Error', 'Failed to load session details');
      }
    } catch (e) {
      debugPrint('❌ Unexpected error fetching session details: $e');
      Get.snackbar('Error', 'Failed to load session details');
    } finally {
      isLoading.value = false;
    }
  }

  /// Load the logged-in player's attendance status
  void _loadPlayerAttendanceStatus() {
    if (sessionData.value == null || playerId.isEmpty) {
      debugPrint('⚠️ No session data or player ID');
      return;
    }

    final attendanceDetails =
        sessionData.value!['attendanceDetails'] as List<dynamic>?;

    debugPrint('📋 Looking for attendance for playerId: ${playerId.value}');
    debugPrint('📊 Attendance Details: $attendanceDetails');

    if (attendanceDetails == null || attendanceDetails.isEmpty) {
      debugPrint('⚠️ No attendance details found');
      isAttending.value = null;
      return;
    }

    // Find the current player in attendance details
    for (var attendance in attendanceDetails) {
      try {
        // Handle both nested playerId object and string playerId
        final playerIdValue = attendance['playerId'];
        String playerIdFromAttendance;

        if (playerIdValue is Map) {
          playerIdFromAttendance =
              playerIdValue['_id'] ?? playerIdValue['id'] ?? '';
        } else {
          playerIdFromAttendance = playerIdValue.toString();
        }

        debugPrint(
          '🔍 Checking attendance: playerIdFromAttendance=$playerIdFromAttendance vs playerId=${playerId.value}',
        );

        if (playerIdFromAttendance == playerId.value) {
          isAttending.value = attendance['isAttending'];
          absenceReason.value = attendance['absenceReason'] ?? '';
          absenceReasonController.text = absenceReason.value;

          // Mark as submitted since attendance is already set (loaded from API)
          isAttendanceSubmitted.value = isAttending.value != null;

          debugPrint(
            '✅ Player attendance found: ${isAttending.value} | Reason: ${absenceReason.value}',
          );
          return;
        }
      } catch (e) {
        debugPrint('❌ Error parsing attendance entry: $e');
        continue;
      }
    }

    debugPrint(
      '⚠️ Player not found in attendance details. Current playerId: ${playerId.value}',
    );
    isAttending.value = null;
  }

  /// Update session completion status based on date
  void _updateSessionCompletionStatus() {
    final sessionDate = getSessionDate();
    final now = DateTime.now();

    // Check if session is in the past (completed)
    isSessionCompleted.value = sessionDate != null && sessionDate.isBefore(now);

    debugPrint('🕐 Session completed: ${isSessionCompleted.value}');
    debugPrint('   Session date: $sessionDate');
    debugPrint('   Current time: $now');
    if (sessionDate != null) {
      debugPrint('   Is before now: ${sessionDate.isBefore(now)}');
    }
  }

  /// Get session date from API response
  DateTime? getSessionDate() {
    if (sessionData.value == null) return null;
    try {
      final dateTimeStr = sessionData.value!['dateTime'] as String?;
      if (dateTimeStr != null) {
        return DateTime.parse(dateTimeStr);
      }
    } catch (e) {
      debugPrint('Error parsing session date: $e');
    }
    return null;
  }

  /// Format DateTime to readable string (Jan 15, 2026 at 11:22 AM)
  String formatDateTime(String dateTimeString) {
    try {
      final dateTime = DateTime.parse(dateTimeString);
      final months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      final month = months[dateTime.month - 1];
      final hour = dateTime.hour > 12
          ? dateTime.hour - 12
          : (dateTime.hour == 0 ? 12 : dateTime.hour);
      final minute = dateTime.minute.toString().padLeft(2, '0');
      final period = dateTime.hour >= 12 ? 'PM' : 'AM';

      return '$month ${dateTime.day}, ${dateTime.year} at $hour:$minute $period';
    } catch (e) {
      debugPrint('Error formatting date: $dateTimeString - $e');
      return dateTimeString;
    }
  }

  /// Format field name from camelCase to Title Case
  String formatFieldName(String fieldName) {
    return fieldName
        .replaceAllMapped(RegExp(r'([A-Z])'), (match) => ' ${match.group(1)}')
        .split(' ')
        .map(
          (word) =>
              word.isEmpty ? '' : word[0].toUpperCase() + word.substring(1),
        )
        .join(' ')
        .trim();
  }

  /// Format field value based on type and field name
  String formatFieldValue(String fieldName, dynamic value) {
    if (value == null) {
      return 'N/A';
    }

    if (value is List) {
      if (value.isEmpty) return 'None';
      final filtered = value
          .where((item) => item != null)
          .map((item) => item.toString())
          .toList();
      return filtered.isEmpty ? 'None' : filtered.join(', ');
    } else if (value is bool) {
      return value ? 'Yes' : 'No';
    } else if (value is String) {
      if ((fieldName.contains('date') || fieldName.contains('time')) &&
          (value.contains('T') || value.contains('-'))) {
        return formatDateTime(value);
      }
      return value.trim().isEmpty ? 'N/A' : value.trim();
    } else if (value is num) {
      return value.toString();
    } else if (value is Map) {
      return value.toString();
    }

    return value.toString();
  }

  /// Build list of detail widgets from session data
  List<Map<String, dynamic>> buildDetailsList(Map<String, dynamic> session) {
    final details = <Map<String, dynamic>>[];

    final skipFields = {
      '_id',
      'id',
      'opponentTeamName',
      'opponent',
      'attendanceDetails',
      'createdAt',
      'updatedAt',
      '__v',
    };

    final iconMap = {
      'dateTime': Icons.calendar_today,
      'locationName': Icons.location_on,
      'location': Icons.location_on,
      'competition': Icons.sports,
      'intensity': Icons.flash_on,
      'note': Icons.note,
      'teamId': Icons.group,
      'matchStatus': Icons.info,
      'duration': Icons.timer,
      'coach': Icons.person,
      'sport': Icons.sports_soccer,
    };

    session.forEach((key, value) {
      if (value == null || skipFields.contains(key)) {
        return;
      }

      if (value is String && value.trim().isEmpty) {
        return;
      }

      if (value is List && value.isEmpty) {
        return;
      }

      if (value is Map ||
          (value is List && value.isNotEmpty && value.first is! String)) {
        return;
      }

      debugPrint('✅ Displaying field: $key = $value');

      final displayName = formatFieldName(key);
      final displayValue = formatFieldValue(key, value);
      final icon = iconMap[key];

      details.add({
        'key': key,
        'displayName': displayName,
        'displayValue': displayValue,
        'icon': icon,
      });
    });

    return details;
  }

  /// Update attendance status
  void setAttendance(bool attending) {
    isAttending.value = attending;
    isAttendanceSubmitted.value =
        false; // Reset submitted flag when user changes
    if (attending) {
      absenceReason.value = '';
      absenceReasonController.clear();
    }
  }

  /// Submit attendance
  Future<void> submitAttendance() async {
    if (sessionData.value == null || playerId.isEmpty) {
      Get.snackbar('Error', 'Missing session or player information');
      return;
    }

    try {
      isLoading.value = true;
      final sessionId = sessionData.value!['_id'];
      final endpoint = sessionEndpoint.value;
      Map<String, dynamic>? response;

      final payload = {
        'isAttending': isAttending.value,
        'absenceReason': (isAttending.value == true)
            ? null
            : absenceReasonController.text,
      };

      // Log session info for debugging
      debugPrint('📋 Session ID: $sessionId');
      debugPrint('📊 Session endpoint tracked as: $endpoint');
      debugPrint(
        '📝 All session data keys: ${sessionData.value?.keys.toList()}',
      );

      // Try the primary endpoint first
      try {
        debugPrint('🔍 Trying PUT /$endpoint/$sessionId/response');
        response = await _api.put<Map<String, dynamic>>(
          path: '/$endpoint/$sessionId/response',
          data: payload,
        );
        debugPrint('✅ Submitted to $endpoint');
      } catch (e) {
        debugPrint('⚠️ $endpoint failed: $e');
        debugPrint('⚠️ Trying fallback endpoints...');

        // Try fallback endpoints
        final endpoints = ['matchSession', 'gymSession', 'recoverySession'];

        for (final fallbackEndpoint in endpoints) {
          if (fallbackEndpoint == endpoint) continue; // Skip primary endpoint

          try {
            debugPrint('🔍 Trying PUT /$fallbackEndpoint/$sessionId/response');
            response = await _api.put<Map<String, dynamic>>(
              path: '/$fallbackEndpoint/$sessionId/response',
              data: payload,
            );
            sessionEndpoint.value = fallbackEndpoint;
            debugPrint('✅ Submitted to $fallbackEndpoint (updated endpoint)');
            break;
          } catch (e2) {
            debugPrint('⚠️ $fallbackEndpoint failed: $e2');
            continue;
          }
        }

        // If all patch attempts failed, log detailed error
        if (response == null) {
          debugPrint('❌ All endpoints returned null or failed');
          throw Exception('All attendance endpoints failed');
        }
      }

      debugPrint('✅ Attendance submitted successfully');
      isAttendanceSubmitted.value =
          true; // Mark as submitted - button will hide
      Get.snackbar('Success', 'Attendance marked successfully');

      // Refresh session details
      await fetchSessionDetails(sessionId);
    } catch (e) {
      debugPrint('❌ Error submitting attendance: $e');
      Get.snackbar('Error', 'Failed to submit attendance: $e');
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    absenceReasonController.dispose();
    super.onClose();
  }
}
