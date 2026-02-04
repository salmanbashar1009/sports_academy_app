import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../constants/session_form_constants.dart';

/// Manages all observable states for the Session Form
class SessionFormState {
  // Basic form states
  final repeatSession = false.obs;
  final repeatDates = <DateTime>[].obs;
  final postReminderToNoticeBoard = false.obs;
  final specifyMeetTime = false.obs;
  final setReminder = false.obs;

  // Date & Time
  final selectedDate = Rx<DateTime?>(null);
  final selectedTime = Rx<TimeOfDay?>(null);
  final meetTime = Rx<TimeOfDay?>(null);

  // Duration & Intensity
  final reminderDuration = 24.obs;
  final selectedDuration = 5.obs;
  final selectedIntensity = 'Selected Intensity (optional)'.obs;
  final selectedSport = 'gaelic'.obs;

  // Session Type & Management
  final selectedSessionType = 'Training'.obs;
  final strengthSessionType = 'Select Type'.obs;
  final customGymType = ''.obs;
  final selectedMember = 'Coach'.obs;
  final selectedCompetition = 'League'.obs;

  // Collections
  final players = <String>[].obs;
  final selectedExercises = <String>[].obs;
  final selectedMediaFiles = <XFile>[].obs;
  final allMockPlayers = <Map<String, dynamic>>[].obs;
  final opponentTeams = <Map<String, dynamic>>[].obs;
  final selectedOpponent = ''.obs;

  // Loading & UI states
  final isLoading = false.obs;

  // Form Validation Errors
  final dateTimeError = ''.obs;
  final durationError = ''.obs;
  final intensityError = ''.obs;
  final noteError = ''.obs;
  final playersError = ''.obs;
  final locationError = ''.obs;
  final opponentError = ''.obs;
  final competitionError = ''.obs;

  // Static dropdown lists
  final sessionTypes = SessionFormConstants.sessionTypes;
  final gymCategories = SessionFormConstants.gymCategories;
  final intensity = SessionFormConstants.intensityLevels;
  final members = SessionFormConstants.teamMembers;
  final competitions = SessionFormConstants.competitions;
  final exercisesList = SessionFormConstants.exercises;

  /// Clear all errors
  void clearErrors() {
    dateTimeError.value = '';
    durationError.value = '';
    intensityError.value = '';
    noteError.value = '';
    playersError.value = '';
    locationError.value = '';
    opponentError.value = '';
    competitionError.value = '';
  }

  /// Reset form to initial state
  void reset() {
    selectedDate.value = null;
    selectedTime.value = null;
    selectedDuration.value = 5;
    selectedIntensity.value = 'Medium';
    players.clear();
    selectedExercises.clear();
    selectedMediaFiles.clear();
    repeatSession.value = false;
    repeatDates.clear();
    selectedCompetition.value = 'League';
    setReminder.value = false;
    meetTime.value = null;
    selectedOpponent.value = '';
    clearErrors();
  }
}
