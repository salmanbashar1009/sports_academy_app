import 'dart:ui';

import 'package:bikelog_strive_app/app/modules/team/personal_season_details/modules/views/personal_season_details_modules_view.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

class PersonalSeasonModulesController extends GetxController {
  // Observable list of gym sessions
  final gymSessions = <GymSession>[].obs;

  // Loading state
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadGymSessions();
  }

  // Load gym sessions (replace with actual API call)
  Future<void> loadGymSessions() async {
    try {
      isLoading.value = true;

      // Simulated data - replace with actual API call
      await Future.delayed(const Duration(seconds: 1));

      gymSessions.value = [
        GymSession(
          id: '1',
          dateTime: 'January 15, 2026  7:00 PM',
          gymName: 'GYM A',
          statusColor: const Color(0xFF4CAF50),
          locationImage: 'assets/images/onboarding/onboardingThird.png',
          gymLocation: LatLng(37.755, -122.447),
          mapRadius: 50,
        ),
        GymSession(
          id: '2',
          dateTime: 'January 16, 2026  8:00 PM',
          gymName: 'GYM B',
          statusColor: const Color(0xFFFF9800),
          locationImage: 'assets/images/onboarding/onboardingThird.png',
          gymLocation: LatLng(37.765, -122.457),
          mapRadius: 50,
        ),
        GymSession(
          id: '3',
          dateTime: 'January 17, 2026  6:30 PM',
          gymName: 'GYM C',
          statusColor: const Color(0xFF2196F3),
          locationImage: 'assets/images/onboarding/onboardingThird.png',
          gymLocation: LatLng(37.745, -122.437),
          mapRadius: 50,
        ),
        GymSession(
          id: '4',
          dateTime: 'January 18, 2026  7:30 PM',
          gymName: 'GYM D',
          statusColor: const Color(0xFFF44336),
          locationImage: 'assets/images/onboarding/onboardingThird.png',
          gymLocation: LatLng(37.775, -122.467),
          mapRadius: 50,
        ),
      ];
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load gym sessions: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Navigate to session details
  void navigateToDetails(String sessionId) {
    Get.to(() =>  PersonalSeasonDetailsModulesView(), arguments: sessionId);
  }

  // Refresh sessions
  Future<void> refreshSessions() async {
    await loadGymSessions();
  }

  // Filter sessions by status (if needed)
  List<GymSession> getSessionsByStatus(Color statusColor) {
    return gymSessions.where((s) => s.statusColor == statusColor).toList();
  }
}

// Model class for Gym Session
class GymSession {
  final String id;
  final String dateTime;
  final String gymName;
  final Color statusColor;
  final String locationImage;
  final LatLng gymLocation;
  final double mapRadius;

  GymSession({
    required this.id,
    required this.dateTime,
    required this.gymName,
    required this.statusColor,
    required this.locationImage,
    required this.gymLocation,
    required this.mapRadius,
  });

  // Factory method to create from JSON
  factory GymSession.fromJson(Map<String, dynamic> json) {
    return GymSession(
      id: json['id'] ?? '',
      dateTime: json['dateTime'] ?? '',
      gymName: json['gymName'] ?? '',
      statusColor: Color(json['statusColor'] ?? 0xFF4CAF50),
      locationImage: json['locationImage'] ?? '',
      gymLocation: LatLng(
        json['latitude'] ?? 0.0,
        json['longitude'] ?? 0.0,
      ),
      mapRadius: json['mapRadius']?.toDouble() ?? 50.0,
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'dateTime': dateTime,
      'gymName': gymName,
      'statusColor': statusColor.value,
      'locationImage': locationImage,
      'latitude': gymLocation.latitude,
      'longitude': gymLocation.longitude,
      'mapRadius': mapRadius,
    };
  }
}
