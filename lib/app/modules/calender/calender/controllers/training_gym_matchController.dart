import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/services/api_services/api_service.dart';
import '../../../../core/services/storage_service/storage_service.dart';
import '../../../../core/urls/urls.dart';
import '../models/calendar_session_model.dart';

class EventDetailsController extends GetxController {
  final ApiService _apiService = ApiService();
  final StorageService _storageService = StorageService();

  // Observable variables
  final eventTitle = ''.obs;
  final eventDate = ''.obs;
  final eventTime = ''.obs;
  final eventLocation = ''.obs;
  final matchNotes = ''.obs;
  
  // Location coordinates
  final locationCoordinates = Rxn<LatLng>();
  final locationName = ''.obs;
  final isLoadingLocation = false.obs;
  
  // Media files (photos from API)
  final mediaFiles = <String>[].obs;

  // Attendance list
  final attendanceList = <AttendanceModel>[].obs;

  // Loading state
  final isLoading = false.obs;
  
  // Session ID
  String? sessionId;
  CalendarSession? currentSession;

  @override
  void onInit() {
    super.onInit();
    // Will be called with session data from calendar view
  }
  
  // Initialize with session data
  void initializeWithSession(CalendarSession session) {
    currentSession = session;
    sessionId = session.id;
    loadEventDetails();
  }

  // Load event details from API
  Future<void> loadEventDetails() async {
    if (currentSession == null) {
      debugPrint('⚠️ Current session is null');
      return;
    }

    try {
      isLoading.value = true;

      // Build query parameters - same as calendar API
      final teamId = _storageService.teamId;
      final playerId = _storageService.playerId;
      
      if (teamId == null) {
        debugPrint('⚠️ Team ID is null');
        return;
      }

      // Get current date info from session
      final sessionDate = currentSession!.date;
      final year = sessionDate.year;
      final month = sessionDate.month;
      
      // Calculate week number
      final firstDayOfMonth = DateTime(year, month, 1);
      final daysDifference = sessionDate.difference(firstDayOfMonth).inDays;
      final week = (daysDifference / 7).floor() + 1;

      final queryParams = {
        'teamId': teamId,
        'view': 'month',
        'year': year.toString(),
        'month': month.toString(),
        'week': week.toString(),
      };

      // Add playerId if available
      if (playerId != null) {
        queryParams['playerId'] = playerId;
      }

      debugPrint('📅 Fetching session details with params: $queryParams');

      final response = await _apiService.get<Map<String, dynamic>>(
        path: Urls.calendarSessions,
        query: queryParams,
      );

      if (response != null && response['data'] != null) {
        debugPrint('📦 Session Details Response: $response');
        _parseSessionDetails(response['data']);
      }
    } catch (e) {
      debugPrint('❌ Error fetching session details: $e');
      Get.snackbar(
        'Error',
        'Failed to load session details',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Parse session details from API response
  void _parseSessionDetails(dynamic data) {
    try {
      Map<String, dynamic> sessionData;
      
      // Handle if data is a Map with session types
      if (data is Map<String, dynamic>) {
        // Try to find the session by ID in different session type arrays
        sessionData = _findSessionInData(data) ?? {};
      } else {
        sessionData = {};
      }

      // Set basic info
      eventTitle.value = sessionData['type']?.toString().toUpperCase() ?? 
                        currentSession?.type.toUpperCase() ?? 'Session';
      
      eventDate.value = _formatDate(sessionData['date'] ?? currentSession?.date);
      
      eventTime.value = '${sessionData['startTime'] ?? currentSession?.startTime ?? ''} - ${sessionData['endTime'] ?? currentSession?.endTime ?? ''}';
      
      eventLocation.value = sessionData['location']?.toString() ?? 
                           currentSession?.location ?? 
                           'Location not specified';
      
      matchNotes.value = sessionData['notes']?.toString() ?? 
                        sessionData['description']?.toString() ?? 
                        'No notes available';

      // Parse location coordinates
      _parseLocationCoordinates(sessionData);

      // Parse attendance
      _parseAttendance(sessionData);

      // Parse media files
      _parseMediaFiles(sessionData);

    } catch (e) {
      debugPrint('❌ Error parsing session details: $e');
    }
  }

  // Find session in nested data structure
  Map<String, dynamic>? _findSessionInData(Map<String, dynamic> data) {
    // Check if data directly contains session info
    if (data.containsKey('_id') || data.containsKey('id')) {
      return data;
    }

    // Search in nested arrays (training, gym, match, recovery)
    for (var value in data.values) {
      if (value is List) {
        for (var item in value) {
          if (item is Map<String, dynamic>) {
            final id = item['_id'] ?? item['id'];
            if (id == sessionId) {
              return item;
            }
          }
        }
      }
    }

    return null;
  }

  // Parse location coordinates from API
  void _parseLocationCoordinates(Map<String, dynamic> data) {
    try {
      // Check for different possible location formats
      if (data['locationCoordinates'] != null) {
        final coords = data['locationCoordinates'];
        if (coords is Map) {
          final lat = double.tryParse(coords['latitude']?.toString() ?? '');
          final lng = double.tryParse(coords['longitude']?.toString() ?? '');
          if (lat != null && lng != null) {
            locationCoordinates.value = LatLng(lat, lng);
            _fetchLocationName(lat, lng);
            return;
          }
        }
      }

      // Check for lat/lng fields
      if (data['latitude'] != null && data['longitude'] != null) {
        final lat = double.tryParse(data['latitude']?.toString() ?? '');
        final lng = double.tryParse(data['longitude']?.toString() ?? '');
        if (lat != null && lng != null) {
          locationCoordinates.value = LatLng(lat, lng);
          _fetchLocationName(lat, lng);
          return;
        }
      }

      // Check for coordinates array [lat, lng]
      if (data['coordinates'] is List) {
        final coords = data['coordinates'] as List;
        if (coords.length >= 2) {
          final lat = double.tryParse(coords[0]?.toString() ?? '');
          final lng = double.tryParse(coords[1]?.toString() ?? '');
          if (lat != null && lng != null) {
            locationCoordinates.value = LatLng(lat, lng);
            _fetchLocationName(lat, lng);
            return;
          }
        }
      }

      // Default location if not provided
      locationCoordinates.value = const LatLng(37.755, -122.447);
      _fetchLocationName(37.755, -122.447);
    } catch (e) {
      debugPrint('❌ Error parsing location coordinates: $e');
      locationCoordinates.value = const LatLng(37.755, -122.447);
      locationName.value = 'Location not available';
    }
  }

  // Fetch location name from coordinates using reverse geocoding
  Future<void> _fetchLocationName(double lat, double lng) async {
    try {
      isLoadingLocation.value = true;
      locationName.value = 'Loading location...';

      debugPrint('🗺️ Fetching location name for: $lat, $lng');

      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        
        // Build location name from available components
        List<String> nameParts = [];
        
        if (place.name != null && place.name!.isNotEmpty) {
          nameParts.add(place.name!);
        }
        if (place.locality != null && place.locality!.isNotEmpty) {
          nameParts.add(place.locality!);
        }
        if (place.subAdministrativeArea != null && 
            place.subAdministrativeArea!.isNotEmpty &&
            place.subAdministrativeArea != place.locality) {
          nameParts.add(place.subAdministrativeArea!);
        }
        if (place.country != null && place.country!.isNotEmpty) {
          nameParts.add(place.country!);
        }

        final fullLocationName = nameParts.join(', ');
        locationName.value = fullLocationName.isNotEmpty 
            ? fullLocationName 
            : 'Lat: ${lat.toStringAsFixed(4)}, Lng: ${lng.toStringAsFixed(4)}';

        debugPrint('✅ Location name: ${locationName.value}');
      } else {
        locationName.value = 'Lat: ${lat.toStringAsFixed(4)}, Lng: ${lng.toStringAsFixed(4)}';
      }
    } catch (e) {
      debugPrint('❌ Error fetching location name: $e');
      locationName.value = 'Lat: ${lat.toStringAsFixed(4)}, Lng: ${lng.toStringAsFixed(4)}';
    } finally {
      isLoadingLocation.value = false;
    }
  }

  // Parse attendance from API
  void _parseAttendance(Map<String, dynamic> data) {
    try {
      final List<AttendanceModel> attendance = [];

      // Check for assignedPlayers or attendance array
      List<dynamic>? players;
      
      if (data['attendance'] is List) {
        players = data['attendance'] as List;
      } else if (data['assignedPlayers'] is List) {
        players = data['assignedPlayers'] as List;
      } else if (data['players'] is List) {
        players = data['players'] as List;
      }

      if (players != null) {
        for (var player in players) {
          if (player is Map<String, dynamic>) {
            attendance.add(AttendanceModel.fromJson(player));
          }
        }
      }

      attendanceList.value = attendance;
      debugPrint('✅ Parsed ${attendance.length} attendance records');
    } catch (e) {
      debugPrint('❌ Error parsing attendance: $e');
      attendanceList.value = [];
    }
  }

  // Parse media files from API
  void _parseMediaFiles(Map<String, dynamic> data) {
    try {
      final List<String> files = [];

      // Check for different possible media field names
      if (data['media'] is List) {
        files.addAll((data['media'] as List).map((e) => e.toString()));
      } else if (data['photos'] is List) {
        files.addAll((data['photos'] as List).map((e) => e.toString()));
      } else if (data['images'] is List) {
        files.addAll((data['images'] as List).map((e) => e.toString()));
      } else if (data['attachments'] is List) {
        files.addAll((data['attachments'] as List).map((e) => e.toString()));
      }

      mediaFiles.value = files;
      debugPrint('✅ Parsed ${files.length} media files');
    } catch (e) {
      debugPrint('❌ Error parsing media files: $e');
      mediaFiles.value = [];
    }
  }

  // Format date
  String _formatDate(dynamic date) {
    if (date == null) return '';
    
    try {
      DateTime dateTime;
      if (date is DateTime) {
        dateTime = date;
      } else if (date is String) {
        dateTime = DateTime.parse(date);
      } else {
        return '';
      }
      
      return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}';
    } catch (e) {
      return date.toString();
    }
  }

  // Update attendance status
  void updateAttendanceStatus(String id, AttendanceStatus newStatus) {
    final index = attendanceList.indexWhere((item) => item.id == id);
    if (index != -1) {
      attendanceList[index].status = newStatus;
      attendanceList.refresh();

      // TODO: Call API to update status on backend
      // await apiService.updateAttendance(id, newStatus);
    }
  }

  // Add note to attendance
  void updateAttendanceNote(String id, String note) {
    final index = attendanceList.indexWhere((item) => item.id == id);
    if (index != -1) {
      attendanceList[index].note = note;
      attendanceList.refresh();

      // TODO: Call API to update note on backend
    }
  }

  // Update match notes
  void updateMatchNotes(String notes) {
    matchNotes.value = notes;

    // TODO: Call API to save notes
    // await apiService.updateMatchNotes(eventId, notes);
  }

  // Get attendance count by status
  int getAttendanceCount(AttendanceStatus status) {
    return attendanceList.where((item) => item.status == status).length;
  }

  // Get total attendance
  int get totalAttendance => attendanceList.length;

  // Get attending percentage
  double get attendingPercentage {
    if (totalAttendance == 0) return 0;
    return (getAttendanceCount(AttendanceStatus.attending) / totalAttendance) * 100;
  }
}

// Attendance Model
class AttendanceModel {
  final String id;
  final String name;
  final String initials;
  AttendanceStatus status;
  String? note;

  AttendanceModel({
    required this.id,
    required this.name,
    required this.initials,
    required this.status,
    this.note,
  });

  // Convert to JSON for API calls
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'initials': initials,
      'status': status.toString().split('.').last,
      'note': note,
    };
  }

  // Create from JSON with flexible parsing
  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    // Parse name
    String name = json['name']?.toString() ?? 
                 json['playerName']?.toString() ?? 
                 json['userName']?.toString() ?? 
                 'Unknown';

    // Parse ID
    String id = json['_id']?.toString() ?? 
               json['id']?.toString() ?? 
               json['playerId']?.toString() ?? 
               '';

    // Generate initials from name
    String initials = _generateInitials(name);

    // Parse status
    AttendanceStatus status = _parseStatus(json['status'] ?? json['attendanceStatus']);

    // Parse note
    String? note = json['note']?.toString() ?? json['reason']?.toString();

    return AttendanceModel(
      id: id,
      name: name,
      initials: initials,
      status: status,
      note: note,
    );
  }

  // Generate initials from name
  static String _generateInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.isEmpty) return '??';
    if (parts.length == 1) return parts[0].substring(0, 1).toUpperCase();
    return '${parts[0][0]}${parts[parts.length - 1][0]}'.toUpperCase();
  }

  // Parse attendance status
  static AttendanceStatus _parseStatus(dynamic status) {
    if (status == null) return AttendanceStatus.pending;
    
    final statusStr = status.toString().toLowerCase();
    
    if (statusStr.contains('attend') || statusStr.contains('present') || statusStr == 'true') {
      return AttendanceStatus.attending;
    } else if (statusStr.contains('not') || statusStr.contains('absent') || statusStr == 'false') {
      return AttendanceStatus.notAttending;
    } else {
      return AttendanceStatus.pending;
    }
  }
}

enum AttendanceStatus {
  attending,
  notAttending,
  pending,
}