import 'package:flutter/material.dart';
import 'package:get/get.dart' hide MultipartFile, FormData;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart' hide FormData, MultipartFile;
import 'package:file_picker/file_picker.dart';
import 'package:dio/dio.dart';
import 'package:bikelog_strive_app/app/core/services/api_services/api_service.dart';

import '../../../data/models/session_form/session_form_model.dart';

class SessionFormController extends GetxController {
  /// =====================
  /// BASIC STATES
  /// =====================
  RxBool repeatSession = false.obs;

  Rx<DateTime?> selectedDate = Rx<DateTime?>(null);
  Rx<TimeOfDay?> selectedTime = Rx<TimeOfDay?>(null);

  final form = SessionFormModel().obs;

  final locationController = TextEditingController();
  final notesController = TextEditingController();
  final playerSelectionTextController = TextEditingController();

  /// =====================
  /// SESSION TYPE
  /// =====================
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

  /// =====================
  /// INTENSITY
  /// =====================
  var selectedIntensity = 'Selected Intensity (optional)'.obs;
  final List<String> intensity = [
    'Selected Intensity (optional)',
    'Light',
    'Medium',
    'Hard',
  ];

  /// =====================
  /// MEMBER & COMPETITION
  /// =====================
  var selectedMember = 'Coach'.obs;
  final List<String> members = [
    'Coach',
    'Strength & Conditioning coach',
    'Selector',
    'Stat',
    'Kit Manager',
  ];

  var selectedCompetition = 'League'.obs;
  final List<String> competitions = [
    'League',
    'Challenge game',
    'Championship',
    'Cup',
  ];

  /// =====================
  /// PLAYERS
  /// =====================
  final RxList<String> players = <String>[].obs;

  void addPlayer(String name) {
    final trimmed = name.trim();
    if (trimmed.isNotEmpty && !players.contains(trimmed)) {
      players.add(trimmed);
      playerSelectionTextController.clear();
    }
  }

  void removePlayer(String name) {
    players.remove(name);
  }

  /// =====================
  /// DATE & TIME PICKER
  /// =====================
  Future<void> pickDateTime(BuildContext context) async {
    final now = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: form.value.dateTime ?? now,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (date == null) return;

    if (!context.mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(form.value.dateTime ?? now),
    );
    if (time == null) return;

    final combined = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    form.update((f) => f?.dateTime = combined);
  }

  /// =====================
  /// LOAD EXISTING DATA
  /// =====================
  void loadData(SessionFormModel? data) {
    if (data == null) return;

    form.value = data;
    locationController.text = data.location ?? '';
    notesController.text = data.notes ?? '';
  }

  /// =====================
  /// FILE PICKER
  /// =====================
  String? _pickedFilePath;

  // File variable to store selected media
  PlatformFile? selectedMediaFile;

  /// file picker method
  Future<void> pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'mp4', 'mp3', 'pdf', 'docx'],
    );

    if (result != null && result.files.single.path != null) {
      _pickedFilePath = result.files.single.path!;
      debugPrint('Picked file: $_pickedFilePath');
      selectedMediaFile = result.files.first;
      debugPrint(
        'Picked: ${selectedMediaFile!.name} (${selectedMediaFile!.path})',
      );
      update(); // Trigger UI update if necessary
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
      final intensity =
          selectedIntensity.value == 'Selected Intensity (optional)'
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

      debugPrint(
        'Creating session: teamId=$teamId, coachId=$coachId, date=$dateTime',
      );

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
        formData.files.add(
          MapEntry(
            'media',
            await MultipartFile.fromFile(
              selectedMediaFile!.path!,
              filename: selectedMediaFile!.name,
            ),
          ),
        );
      }

      final response = await _api.post<Map<String, dynamic>>(
        path: '/trainingSession/',
        data: formData,
      );

      debugPrint('Create Session Response: $response');

      if (response != null &&
          (response['success'] == true || response['success'] == 'true')) {
        Get.snackbar('Success', 'Training session created successfully');
        // Clear form or navigate back
        Get.back();
      } else {
        Get.snackbar(
          'Error',
          response?['message'] ?? 'Failed to create session',
        );
      }
    } catch (e) {
      debugPrint('Error creating session: $e');
      Get.snackbar('Error', 'An error occurred: $e');
    }
  }

  /// =====================
  /// SUBMIT SESSION
  /// =====================
  Future<void> submitTrainingSession() async {
    try {
      final storage = const FlutterSecureStorage();
      final token = await storage.read(key: 'accessToken');
      final teamId = await storage.read(key: 'teamId');
      final coachId = await storage.read(key: 'userId');

      if (token == null || teamId == null || coachId == null) {
        debugPrint('Missing auth data');
        return;
      }

      final dt = form.value.dateTime;
      if (dt == null) {
        debugPrint('Date/time not selected');
        return;
      }

      String intensityValue = selectedIntensity.value.trim();
      if (intensityValue == 'Selected Intensity (optional)') {
        intensityValue = '';
      }
      intensityValue = intensityValue.toLowerCase();

      const allowed = ['light', 'medium', 'hard', ''];
      if (!allowed.contains(intensityValue)) {
        debugPrint('Invalid intensity');
        return;
      }

      final note = notesController.text.trim();
      if (note.length < 10) {
        debugPrint('Note must be at least 10 characters');
        return;
      }

      final formData = FormData();

      if (_pickedFilePath != null) {
        formData.files.add(
          MapEntry(
            'files',
            await MultipartFile.fromFile(
              _pickedFilePath!,
              filename: _pickedFilePath!.split('/').last,
            ),
          ),
        );
      }

      formData.fields
        ..add(MapEntry('teamId', teamId))
        ..add(MapEntry('coachId', coachId))
        ..add(MapEntry('dateTime', dt.toUtc().toIso8601String()))
        ..add(MapEntry('note', note))
        ..add(MapEntry('locationName', locationController.text))
        ..add(MapEntry('intensity', intensityValue))
        ..add(MapEntry('isRepeatSession', repeatSession.value.toString()));

      final response = await ApiService().createTrainingSession(
        path: '/trainingSession/',
        formData: formData,
        token: token,
        rawToken: true,
      );

      debugPrint('Training session response: $response');
    } catch (e) {
      debugPrint('Submit error: $e');
    }
  }

  /// =====================
  /// CLEANUP
  /// =====================
  @override
  void onClose() {
    locationController.dispose();
    notesController.dispose();
    playerSelectionTextController.dispose();
    super.onClose();
  }
}
