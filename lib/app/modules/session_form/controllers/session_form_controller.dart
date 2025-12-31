import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart' hide FormData, MultipartFile;
import 'package:file_picker/file_picker.dart';

import 'package:dio/dio.dart';

import '../../../core/services/api_services/api_service.dart';
import '../../../data/models/session_form/session_form_model.dart';

class SessionFormController extends GetxController {
    /// repeat session checkbox
    RxBool repeatSession = false.obs;
  // Add these for date and time selection
  Rx<DateTime?> selectedDate = Rx<DateTime?>(null);
  Rx<TimeOfDay?> selectedTime = Rx<TimeOfDay?>(null);
  // Implement SessionFormController

  final form = SessionFormModel().obs;

  final locationController = TextEditingController().obs;
  final notesController = TextEditingController().obs;

  /// session type controller
  var selectedSessionType = 'Training'.obs;
  final List<String> sessionTypes = ['Training', 'Match', 'Recovery'];

  var strengthSessionType = 'GYM'.obs;
  final List<String> gymCategories = [
    'GYM',
    'Gym – Upper Body',
    'Gym – Lower Body',
    'Gym – Full Body',
    'Yoga',
    'Stretching',
    'Running',
    'Cardio',
    'Others',
  ];

  var selectedIntensity = 'Selected Intensity (optional)'.obs;
  final List<String> intensity = [
    'Selected Intensity (optional)',
    'Light',
    'Medium',
    'Hard',
  ];

  /// member type controller
  var selectedMember = 'Coach'.obs;
  final List<String> members = [
    'Coach',
    'Strength & Conditioning coach',
    'Selector',
    'Stat',
    'Kit Manager',
  ];

  /// competition type controller
  var selectedCompetition = 'League'.obs;
  final List<String> competitions = [
    'League',
    'Challenge game',
    'Championship',
    'Cup',
  ];

  /// players selection controller
  final RxList<String> players = <String>[].obs;
  final TextEditingController playerSelectionTextController =
      TextEditingController();

  void addPlayer(String name) {
    if (name.trim().isNotEmpty && !players.contains(name.trim())) {
      players.add(name.trim());
      playerSelectionTextController.clear();
    }
  }

  void removePlayer(String name) {
    players.remove(name);
  }

  // 🕒 Function to pick date & time
  Future<void> pickDateTime(BuildContext context) async {
    final initialDate = form.value.dateTime ?? DateTime.now();

    // Pick date
    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (date == null) return;

    if (!context.mounted) return;

    // Pick time
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initialDate),
    );
    if (time == null) return;

    // Combine date + time
    final selected = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    form.update((f) => f?.dateTime = selected);
  }

  void loadData(SessionFormModel? data) {
    if (data == null) return;
    form.value = data;
    locationController.value.text = data.location ?? '';
    notesController.value.text = data.notes ?? '';
  }

  // File variable to store selected media
  PlatformFile? selectedMediaFile;

  /// file picker method
  Future<void> pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'mp4', 'mp3', 'pdf', 'docx'],
    );

    if (result != null) {
      selectedMediaFile = result.files.first;
      debugPrint('Picked: ${selectedMediaFile!.name} (${selectedMediaFile!.path})');
      update(); // Trigger UI update if necessary
    } else {
      debugPrint('User canceled');
    }
  }
  
  Future<void> createTrainingSession() async {
    try {
      final storage = const FlutterSecureStorage();
      final teamId = await storage.read(key: 'teamId');
      final coachId = await storage.read(key: 'userId');

      final dateTime = form.value.dateTime;
      final note = notesController.value.text;
      final locationName = locationController.value.text;
      final intensity = selectedIntensity.value == 'Selected Intensity (optional)' 
          ? 'light' // Default or handle optional
          : selectedIntensity.value.toLowerCase();

      if (teamId == null || coachId == null) {
        Get.snackbar('Error', 'Team or Coach ID missing. Please login again.');
        return;
      }
      
      if (dateTime == null) {
        Get.snackbar('Error', 'Please select a date and time.');
        return;
      }

      debugPrint('Creating session: teamId=$teamId, coachId=$coachId, date=$dateTime');

      final ApiService _api = ApiService();
      
      // Prepare form data
      final formData = FormData.fromMap({
        'teamId': teamId,
        'coachId': coachId,
        'dateTime': dateTime.toIso8601String(),
        'note': note,
        'locationName': locationName,
        'intensity': intensity,
        // 'location': null, // Optional
      });

      if (selectedMediaFile != null && selectedMediaFile!.path != null) {
        formData.files.add(MapEntry(
          'media',
          await MultipartFile.fromFile(
            selectedMediaFile!.path!,
            filename: selectedMediaFile!.name,
          ),
        ));
      }

      final response = await _api.post<Map<String, dynamic>>(
        path: '/trainingSession/',
        data: formData,
      );

      debugPrint('Create Session Response: $response');

      if (response != null && (response['success'] == true || response['success'] == 'true')) {
        Get.snackbar('Success', 'Training session created successfully');
        // Clear form or navigate back
         Get.back();
      } else {
         Get.snackbar('Error', response?['message'] ?? 'Failed to create session');
      }

    } catch (e) {
      debugPrint('Error creating session: $e');
      Get.snackbar('Error', 'An error occurred: $e');
    }
  }

  @override
  void onClose() {
    locationController.value.dispose();
    notesController.value.dispose();
    playerSelectionTextController.dispose();
    super.onClose();
  }
}
