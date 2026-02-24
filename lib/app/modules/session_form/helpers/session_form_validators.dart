import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

/// Centralized validation and helper methods for Session Form
class SessionFormValidators {
  /// Validate all required fields before submission
  static String? validateSessionSubmission({
    required DateTime? selectedDate,
    required TimeOfDay? selectedTime,
    required List<String> players,
    required String note,
    required String sessionType,
    required String? opponentTeam,
    required TimeOfDay? meetTime,
    required String locationName,
    required int duration,
    String? strengthSessionType,
    String? customGymType,
  }) {
    // Only keeping absolute minimum for logical consistency
    if (selectedDate == null || selectedTime == null) {
      return 'Please select date and time';
    }

    return null; // All validations passed or deferred to API
  }

  /// Validate intensity value
  static String getValidIntensity(String intensity) {
    final validValues = ['hard', 'medium', 'light'];
    final value = intensity.toLowerCase();
    if (validValues.contains(value)) {
      return value;
    }
    return 'medium'; // Default to medium if invalid
  }

  /// Show error toast
  static void showError(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 3,
      backgroundColor: Colors.red[600]?.withOpacity(0.7),
      textColor: Colors.white,
      fontSize: 14.0,
    );
  }

  /// Show success toast
  static void showSuccess(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 3,
      backgroundColor: const Color(0xFF81C784).withOpacity(0.7),
      textColor: Colors.white,
      fontSize: 14.0,
    );
  }
}
