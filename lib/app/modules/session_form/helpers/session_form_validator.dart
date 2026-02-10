import 'package:bikelog_strive_app/app/modules/session_form/constants/session_form_constants.dart';

/// Validation helpers for session form
class SessionFormValidator {
  /// Validate note field - notes are optional
  static String? validateNote(String note) {
    final trimmed = note.trim();
    // Notes are optional, only validate length if provided
    if (trimmed.isNotEmpty &&
        trimmed.length < SessionFormConstants.minNoteLength) {
      return 'Note must be at least ${SessionFormConstants.minNoteLength} characters';
    }
    return null;
  }

  /// Validate location name
  static String? validateLocationName(String location) {
    final trimmed = location.trim();
    if (trimmed.isEmpty) {
      return 'Location is required';
    }
    if (trimmed.length < SessionFormConstants.minLocationLength) {
      return 'Location must be at least ${SessionFormConstants.minLocationLength} characters';
    }
    return null;
  }

  /// Validate opponent team name
  static String? validateOpponentTeam(String opponent) {
    final trimmed = opponent.trim();
    if (trimmed.isEmpty) {
      return 'Please enter opponent team name';
    }
    return null;
  }

  /// Validate selected date/time
  static String? validateDateTime(DateTime? dateTime) {
    if (dateTime == null) {
      return 'Please select date and time';
    }
    return null;
  }

  /// Validate at least one player selected (for gym sessions)
  static String? validatePlayersSelected(
    List<String> selectedPlayers,
    List<String> taggedPlayers,
  ) {
    if (selectedPlayers.isEmpty && taggedPlayers.isEmpty) {
      return 'Please select at least one player OR assign lineup first';
    }
    return null;
  }

  /// Validate at least one exercise selected (for gym sessions)
  static String? validateExercisesSelected(List<String> exercises) {
    if (exercises.isEmpty) {
      return 'Please select at least one exercise';
    }
    return null;
  }

  /// Validate session type
  static String? validateSessionType(String type) {
    if (type.trim().isEmpty) {
      return 'Please select session type';
    }
    return null;
  }

  /// Check if authentication data is available
  static String? validateAuthData({
    required String? token,
    required String? teamId,
    required String? coachId,
    bool requireCoachId = false,
  }) {
    if (token == null || teamId == null) {
      return 'Missing authentication data. Please login again.';
    }
    if (requireCoachId && coachId == null) {
      return 'Coach ID is required for this session type';
    }
    return null;
  }
}
