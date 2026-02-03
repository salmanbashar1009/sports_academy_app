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
  }) {
    // Check date/time
    if (selectedDate == null || selectedTime == null) {
      return 'Please select date and time';
    }

    // Check players
    if (players.isEmpty) {
      return 'Please select at least one player';
    }

    // Check note
    if (note.trim().isEmpty) {
      return 'Please add a note for this session';
    }
    if (note.trim().length < 10) {
      return 'Note must be at least 10 characters long';
    }

    // For match sessions, validate opponent and meetAt time
    if (sessionType == 'Match') {
      if (opponentTeam?.trim().isEmpty ?? true) {
        return 'Please enter opponent team name';
      }
      if (meetTime == null) {
        return 'Please select meet time';
      }
    }

    return null; // All validations passed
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
      backgroundColor: Colors.red[600],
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
      backgroundColor: const Color(0xFF81C784),
      textColor: Colors.white,
      fontSize: 14.0,
    );
  }
}
