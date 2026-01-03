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
  final List<String> sessionTypes = ['Training', 'Match', 'Recovery', 'GYM'];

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
  /// MOCK PLAYERS DATA
  /// =====================
  /// =====================
  /// API PLAYERS DATA
  /// =====================
  // We'll store the API result here. Each item is a Map.
  final RxList<Map<String, dynamic>> allMockPlayers = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    // Fetch players when controller initializes
    fetchTeamMembers();
  }

  Future<void> fetchTeamMembers() async {
    try {
      final storage = const FlutterSecureStorage();
      final teamId = await storage.read(key: 'teamId'); 
      // If teamId is missing in storage, you might want a fallback or return.
      // For this specific request, the user gave a specific ID: 6950c926376d8c8ed189b562
      // But let's try to use the dynamic teamId from storage if available, 
      // ensuring we match the app's logic. If the user insists on that specific one,
      // I can hardcode it, but dynamic is better. 
      // However, seeing the previous conversation, I should probably stick to `teamId`
      // from storage which is used in createTrainingSession.
      
      final usedTeamId = teamId ?? '6950c926376d8c8ed189b562'; // Fallback to provided ID if null

      debugPrint('Fetching members for team: $usedTeamId');

      final response = await ApiService().get<Map<String, dynamic>>(
        path: '/team/$usedTeamId',
      );

      if (response != null && response['data'] != null) {
        final teamData = response['data'];
        if (teamData['teamMembers'] != null) {
          final List<dynamic> members = teamData['teamMembers'];
          allMockPlayers.clear();
          final Set<String> addedIds = {};

          for (var item in members) {
             final id = item['_id'] ?? '';
             if (addedIds.contains(id)) continue;
             addedIds.add(id);

             final firstName = item['firstName'] ?? '';
             final lastName = item['lastName'] ?? '';
             final name = '$firstName $lastName'.trim().isEmpty 
                 ? 'Unknown' 
                 : '$firstName $lastName';
                 
             final image = item['imageUrl'] ?? 'https://i.pravatar.cc/150';
             final position = item['position'] ?? 'Player';

             allMockPlayers.add({
               'name': name,
               'image': image,
               'position': position,
               'id': id,
               'email': item['email'],
               'raw': item
             });
          }
        }
      }
    } catch (e) {
      debugPrint('Error fetching team members: $e');
    }
  }


  void togglePlayerSelection(String name) {
    if (players.contains(name)) {
      players.remove(name);
    } else {
      players.add(name);
      
      // Find the player object to print ID
      final player = allMockPlayers.firstWhere(
        (element) => element['name'] == name,
        orElse: () => {},
      );
      
      if (player.isNotEmpty) {
        debugPrint('Selected Player User ID: ${player['id']}');
      }
    }
  }

  /// =====================
  /// EXERCISES
  /// =====================
  final RxList<String> selectedExercises = <String>[].obs;
  final List<String> exercisesList = [
    'Squat',
    'Bench Press',
    'Deadlift',
    'Sumo Squat',
  ];

  void toggleExercise(String exercise) {
    if (selectedExercises.contains(exercise)) {
      selectedExercises.remove(exercise);
    } else {
      selectedExercises.add(exercise);
    }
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

      final ApiService api = ApiService();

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

      final response = await api.post<Map<String, dynamic>>(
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
