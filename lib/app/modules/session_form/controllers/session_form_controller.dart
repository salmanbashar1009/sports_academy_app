import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide MultipartFile, FormData;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart' hide FormData, MultipartFile;
import 'package:file_picker/file_picker.dart';
import 'package:dio/dio.dart';
import 'package:bikelog_strive_app/app/core/services/api_services/api_service.dart';

import '../../../data/models/session_form/session_form_model.dart';
import '../../add_new_session/controllers/add_new_session_controller.dart';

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
  final opponentTeamController = TextEditingController();

  RxBool isLoading = false.obs;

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
  final RxList<Map<String, dynamic>> allMockPlayers =
      <Map<String, dynamic>>[].obs;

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

      final usedTeamId =
          teamId ??
          '6950c926376d8c8ed189b562'; // Fallback to provided ID if null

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
              'raw': item,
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
        // Reload sessions list before returning
        if (Get.isRegistered<AddNewSessionController>()) {
          final addNewSessionController = Get.find<AddNewSessionController>();
          await addNewSessionController.loadSessions();
        }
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
    isLoading.value = true;
    update(); // Notify UI if needed (though RxBool handles Obx)

    // Check if it is a Match session
    if (selectedSessionType.value == 'Match') {
      await createMatchSession();
      return;
    }

    // Check if it is a Recovery session
    if (selectedSessionType.value == 'Recovery') {
      await createRecoverySession();
      return;
    }

    // Check if it is a GYM session
    if (selectedSessionType.value == 'GYM' ||
        selectedMember.value == 'Strength & Conditioning coach') {
      await createGymSession();
      return;
    }

    // Default Training Session Logic
    try {
      debugPrint('🚀 Starting Training Session Submission...');

      final storage = const FlutterSecureStorage();
      final token = await storage.read(key: 'accessToken');
      final teamId = await storage.read(key: 'teamId');
      final coachId = await storage.read(key: 'userId');

      debugPrint(
        '🔑 Auth Data: TeamID: $teamId, CoachID: $coachId, Token Available: ${token != null}',
      );

      if (token == null || teamId == null || coachId == null) {
        debugPrint('❌ Error: Missing auth data');
        Get.snackbar(
          'Error',
          'Missing authentication details. Please log in again.',
        );
        return;
      }

      final dt = form.value.dateTime;
      debugPrint('📅 Selected DateTime: $dt');

      if (dt == null) {
        Get.snackbar('Error', 'Date/time not selected');
        return;
      }

      String intensityValue = selectedIntensity.value.trim();
      if (intensityValue == 'Selected Intensity (optional)') {
        intensityValue = '';
      }
      intensityValue = intensityValue.toLowerCase();
      debugPrint('💪 Intensity: $intensityValue');

      final note = notesController.text.trim();
      debugPrint('📝 Note: $note');

      // Validate Note - must be at least 10 characters
      if (note.isEmpty || note.length < 10) {
        Get.snackbar('Error', 'Note must be at least 10 characters');
        isLoading.value = false;
        return;
      }

      final formData = FormData();

      if (_pickedFilePath != null) {
        debugPrint('📂 Attaching file: $_pickedFilePath');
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
        ..add(MapEntry('location', jsonEncode({'lat': 20, 'lng': 11})))
        ..add(MapEntry('intensity', intensityValue))
        ..add(MapEntry('isRepeatSession', repeatSession.value.toString()));

      debugPrint('📡 Sending POST request to /trainingSession/ ...');

      final response = await ApiService().createTrainingSession(
        path: '/trainingSession/',
        formData: formData,
        token: token,
        rawToken: true,
      );

      debugPrint('📥 API Response: $response');

      if (response != null &&
          (response['success'] == true || response['success'] == 'true')) {
        debugPrint('✅ Success: Training session created.');
        Get.snackbar('Success', 'Training session created successfully');
        // Reload sessions list before returning
        if (Get.isRegistered<AddNewSessionController>()) {
          final addNewSessionController = Get.find<AddNewSessionController>();
          await addNewSessionController.loadSessions();
        }
        Get.back();
      } else {
        debugPrint('❌ API Error Message: ${response?['message']}');
        Get.snackbar(
          'Error',
          response?['message'] ?? 'Failed to create training session',
        );
      }
    } catch (e) {
      debugPrint('❌ Exception in submitTrainingSession: $e');
      Get.snackbar('Error', 'Submit error: $e');
    } finally {
      isLoading.value = false;
      debugPrint('🏁 Submit process finished. isLoading: ${isLoading.value}');
    }
  }

  /// =====================
  /// CREATE GYM SESSION
  /// =====================
  /// =====================
  /// CREATE GYM SESSION
  /// =====================
  Future<void> createGymSession() async {
    isLoading.value = true;
    update(); // Force UI update

    debugPrint('\n🚀 STARTING GYM SESSION CREATION 🚀');

    try {
      final storage = const FlutterSecureStorage();
      final token = await storage.read(key: 'accessToken');
      final teamId = await storage.read(key: 'teamId');

      debugPrint('🔑 Token: ${token != null ? 'Found' : 'Missing'}');
      debugPrint('🔑 TeamID: $teamId');

      if (token == null || teamId == null) {
        debugPrint('❌ Error: Missing auth data');
        if (Get.context != null) {
          ScaffoldMessenger.of(Get.context!).showSnackBar(
            const SnackBar(
              content: Text('Missing auth data or team ID'),
              backgroundColor: Colors.red,
            ),
          );
        }
        isLoading.value = false;
        return;
      }

      final dt = form.value.dateTime;
      debugPrint('📅 DateTime: $dt');

      if (dt == null) {
        debugPrint('❌ Error: Date/Time is null');
        if (Get.context != null) {
          ScaffoldMessenger.of(Get.context!).showSnackBar(
            const SnackBar(
              content: Text('Please select a Date & Time'),
              backgroundColor: Colors.red,
            ),
          );
        }
        isLoading.value = false;
        return;
      }

      // 1. Prepare Players
      final List<String> assignedPlayerIds = [];
      for (final name in players) {
        final playerObj = allMockPlayers.firstWhere(
          (element) => element['name'] == name,
          orElse: () => {},
        );
        if (playerObj.isNotEmpty && playerObj['id'] != null) {
          assignedPlayerIds.add(playerObj['id']);
        }
      }

      // 2. Prepare Data
      final note = notesController.text.trim();
      final locationName = locationController.text.trim();
      // Use toIso8601String by default, but user curl showed simple time "15:30".
      // If the API allows "Date" object string, ISO is best.
      final dateTimeStr = dt.toUtc().toIso8601String();

      final formData = FormData();

      // 3. Add Fields strictly as per curl
      // teamId
      formData.fields.add(MapEntry('teamId', teamId));

      // dateTime
      formData.fields.add(
        MapEntry('dateTime', dateTimeStr),
      ); // or custom format if needed

      // assignedPlayers (Stringified JSON Array)
      formData.fields.add(
        MapEntry('assignedPlayers', jsonEncode(assignedPlayerIds)),
      );

      // exercises (Stringified JSON Array)
      formData.fields.add(MapEntry('exercises', jsonEncode(selectedExercises)));

      // location (Stringified JSON Object) - Hardcoded for now as per request
      formData.fields.add(
        MapEntry('location', jsonEncode({'lat': 10, 'lng': 11})),
      );

      // note
      formData.fields.add(MapEntry('note', note));

      // locationName
      formData.fields.add(MapEntry('locationName', locationName));

      // media
      if (_pickedFilePath != null) {
        debugPrint('📂 Adding media file: $_pickedFilePath');
        formData.files.add(
          MapEntry(
            'media',
            await MultipartFile.fromFile(
              _pickedFilePath!,
              filename: _pickedFilePath!.split('/').last,
            ),
          ),
        );
      }

      // 4. Debug Print Request Payload
      debugPrint('📦 --- REQUEST PAYLOAD ---');
      for (var f in formData.fields) {
        debugPrint('   [${f.key}]: ${f.value}');
      }
      debugPrint('📦 FormData Files:');
      if (formData.files.isEmpty) {
        debugPrint('   (No files attached)');
      } else {
        for (var f in formData.files) {
          debugPrint(
            '   [${f.key}]: FILENAME=${f.value.filename}, PATH=$_pickedFilePath',
          );
        }
      }
      debugPrint('---------------------------');

      // 5. API Call
      debugPrint('📡 Sending POST to /gymSession/');
      final response = await ApiService().createTrainingSession(
        path: '/gymSession/',
        formData: formData,
        token: token,
        rawToken: true,
      );

      // 6. Handle Response
      debugPrint('📥 --- API RESPONSE ---');
      debugPrint('$response');
      debugPrint('-----------------------');

      if (response != null &&
          (response['success'] == true || response['success'] == 'true')) {
        debugPrint('✅ GYM SESSION CREATED SUCCESSFULLY');

        if (Get.context != null) {
          ScaffoldMessenger.of(Get.context!).showSnackBar(
            const SnackBar(
              content: Text('Gym session created successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
        // Reload sessions list before returning
        if (Get.isRegistered<AddNewSessionController>()) {
          final addNewSessionController = Get.find<AddNewSessionController>();
          await addNewSessionController.loadSessions();
        }
        Get.back();
      } else {
        debugPrint('❌ FAILED: ${response?['message']}');
        if (Get.context != null) {
          ScaffoldMessenger.of(Get.context!).showSnackBar(
            SnackBar(
              content: Text(response?['message'] ?? 'Failed to create session'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('❌ EXCEPTION: $e');
      if (Get.context != null) {
        ScaffoldMessenger.of(Get.context!).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      isLoading.value = false;
      debugPrint('🏁 END OF PROCESS');
    }
  }

  /// =====================
  /// CREATE MATCH SESSION
  /// =====================
  Future<void> createMatchSession() async {
    isLoading.value = true;
    update(); // Force UI update

    debugPrint('\n🚀 STARTING MATCH SESSION CREATION 🚀');

    try {
      final storage = const FlutterSecureStorage();
      final token = await storage.read(key: 'accessToken');
      final teamId = await storage.read(key: 'teamId');

      debugPrint('🔑 Token: ${token != null ? 'Found' : 'Missing'}');
      debugPrint('🔑 TeamID: $teamId');

      if (token == null || teamId == null) {
        debugPrint('❌ Error: Missing auth data');
        if (Get.context != null) {
          ScaffoldMessenger.of(Get.context!).showSnackBar(
            const SnackBar(
              content: Text('Missing auth data or team ID'),
              backgroundColor: Colors.red,
            ),
          );
        }
        isLoading.value = false;
        return;
      }

      final dt = form.value.dateTime;
      debugPrint('📅 DateTime: $dt');

      if (dt == null) {
        debugPrint('❌ Error: Date/Time is null');
        if (Get.context != null) {
          ScaffoldMessenger.of(Get.context!).showSnackBar(
            const SnackBar(
              content: Text('Please select a Date & Time'),
              backgroundColor: Colors.red,
            ),
          );
        }
        isLoading.value = false;
        return;
      }

      // Get opponent team name
      final opponentTeamName = opponentTeamController.text.trim();
      if (opponentTeamName.isEmpty) {
        debugPrint('❌ Error: Opponent team name is empty');
        if (Get.context != null) {
          ScaffoldMessenger.of(Get.context!).showSnackBar(
            const SnackBar(
              content: Text('Please enter opponent team name'),
              backgroundColor: Colors.red,
            ),
          );
        }
        isLoading.value = false;
        return;
      }

      // Convert competition value to API format
      final competition = _mapCompetitionValue(selectedCompetition.value);
      debugPrint('🏆 Competition: $competition');

      // Prepare Data
      final note = notesController.text.trim();
      final locationName = locationController.text.trim();
      final dateTimeStr = dt.toUtc().toIso8601String();

      final formData = FormData();

      // Add Fields as per API spec
      formData.fields.add(MapEntry('teamId', teamId));
      formData.fields.add(MapEntry('dateTime', dateTimeStr));
      formData.fields.add(
        MapEntry('location', jsonEncode({'lat': 10, 'lng': 11})),
      );
      formData.fields.add(MapEntry('locationName', locationName));
      formData.fields.add(MapEntry('opponentTeamName', opponentTeamName));
      formData.fields.add(MapEntry('competition', competition));
      formData.fields.add(MapEntry('note', note));
      formData.fields.add(MapEntry('sport', 'soccer')); // Sport field

      // Add media file if present
      if (_pickedFilePath != null) {
        debugPrint('📂 Adding media file: $_pickedFilePath');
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

      // Debug Print Request Payload
      debugPrint('📦 --- REQUEST PAYLOAD ---');
      for (var f in formData.fields) {
        debugPrint('   [${f.key}]: ${f.value}');
      }
      debugPrint('📦 FormData Files:');
      if (formData.files.isEmpty) {
        debugPrint('   (No files attached)');
      } else {
        for (var f in formData.files) {
          debugPrint('   [${f.key}]: FILENAME=${f.value.filename}');
        }
      }
      debugPrint('---------------------------');

      // API Call
      debugPrint('📡 Sending POST to /matchSession/');
      final response = await ApiService().createTrainingSession(
        path: '/matchSession/',
        formData: formData,
        token: token,
        rawToken: true,
      );

      // Handle Response
      debugPrint('📥 --- API RESPONSE ---');
      debugPrint('$response');
      debugPrint('-----------------------');

      if (response != null &&
          (response['success'] == true || response['success'] == 'true')) {
        debugPrint('✅ MATCH SESSION CREATED SUCCESSFULLY');

        if (Get.context != null) {
          ScaffoldMessenger.of(Get.context!).showSnackBar(
            const SnackBar(
              content: Text('Match session created successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
        // Reload sessions list before returning
        if (Get.isRegistered<AddNewSessionController>()) {
          final addNewSessionController = Get.find<AddNewSessionController>();
          await addNewSessionController.loadSessions();
        }
        Get.back();
      } else {
        debugPrint('❌ FAILED: ${response?['message']}');
        if (Get.context != null) {
          ScaffoldMessenger.of(Get.context!).showSnackBar(
            SnackBar(
              content: Text(
                response?['message'] ?? 'Failed to create match session',
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('❌ EXCEPTION: $e');
      if (Get.context != null) {
        ScaffoldMessenger.of(Get.context!).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      isLoading.value = false;
      debugPrint('🏁 END OF PROCESS');
    }
  }

  /// =====================
  /// CREATE RECOVERY SESSION
  /// =====================
  Future<void> createRecoverySession() async {
    isLoading.value = true;
    update();

    debugPrint('\n🚀 STARTING RECOVERY SESSION CREATION 🚀');

    try {
      final storage = const FlutterSecureStorage();
      final token = await storage.read(key: 'accessToken');
      final teamId = await storage.read(key: 'teamId');
      final coachId = await storage.read(key: 'userId');

      debugPrint('🔑 Token: ${token != null ? 'Found' : 'Missing'}');
      debugPrint('🔑 TeamID: $teamId');
      debugPrint('🔑 CoachID: $coachId');

      if (token == null || teamId == null || coachId == null) {
        debugPrint('❌ Error: Missing auth data');
        if (Get.context != null) {
          ScaffoldMessenger.of(Get.context!).showSnackBar(
            const SnackBar(
              content: Text('Missing auth data or team ID'),
              backgroundColor: Colors.red,
            ),
          );
        }
        isLoading.value = false;
        return;
      }

      final dt = form.value.dateTime;
      debugPrint('📅 DateTime: $dt');

      if (dt == null) {
        debugPrint('❌ Error: Date/Time is null');
        if (Get.context != null) {
          ScaffoldMessenger.of(Get.context!).showSnackBar(
            const SnackBar(
              content: Text('Please select a Date & Time'),
              backgroundColor: Colors.red,
            ),
          );
        }
        isLoading.value = false;
        return;
      }

      // Prepare Data
      final note = notesController.text.trim();
      final locationName = locationController.text.trim();

      // Validate Location Name
      if (locationName.isEmpty || locationName.length < 6) {
        debugPrint('❌ Error: Location name must be at least 6 characters');
        if (Get.context != null) {
          ScaffoldMessenger.of(Get.context!).showSnackBar(
            const SnackBar(
              content: Text('Location name must be at least 6 characters'),
              backgroundColor: Colors.red,
            ),
          );
        }
        isLoading.value = false;
        return;
      }

      // Validate Note - must be at least 10 characters
      if (note.isEmpty || note.length < 10) {
        debugPrint('❌ Error: Note must be at least 10 characters');
        if (Get.context != null) {
          ScaffoldMessenger.of(Get.context!).showSnackBar(
            const SnackBar(
              content: Text('Note must be at least 10 characters'),
              backgroundColor: Colors.red,
            ),
          );
        }
        isLoading.value = false;
        return;
      }

      final dateTimeStr = dt.toUtc().toIso8601String();

      String intensityValue = selectedIntensity.value.trim();
      if (intensityValue == 'Selected Intensity (optional)') {
        intensityValue = '';
      }
      intensityValue = intensityValue.toLowerCase();

      final formData = FormData();

      // Add Fields
      formData.fields.add(MapEntry('teamId', teamId));
      formData.fields.add(MapEntry('coachId', coachId));
      formData.fields.add(MapEntry('dateTime', dateTimeStr));
      formData.fields.add(
        MapEntry('location', jsonEncode({'lat': 20, 'lng': 11})),
      );
      formData.fields.add(MapEntry('locationName', locationName));
      formData.fields.add(MapEntry('note', note));
      formData.fields.add(MapEntry('intensity', intensityValue));
      formData.fields.add(
        MapEntry('isRepeatSession', repeatSession.value.toString()),
      );

      // Add Media
      if (_pickedFilePath != null) {
        debugPrint('📂 Adding media file: $_pickedFilePath');
        formData.files.add(
          MapEntry(
            'media',  // Changed from 'files' to 'media'
            await MultipartFile.fromFile(
              _pickedFilePath!,
              filename: _pickedFilePath!.split('/').last,
            ),
          ),
        );
      }

      // Debug Print Request Payload
      debugPrint('📦 --- REQUEST PAYLOAD ---');
      for (var f in formData.fields) {
        debugPrint('   [${f.key}]: ${f.value}');
      }
      debugPrint('---------------------------');

      // API Call
      debugPrint('📡 Sending POST to /recoverySession/');
      final response = await ApiService().createTrainingSession(
        path: '/recoverySession/',
        formData: formData,
        token: token,
        rawToken: true,
      );

      // Handle Response
      debugPrint('📥 --- API RESPONSE ---');
      debugPrint('$response');
      debugPrint('-----------------------');

      if (response != null &&
          (response['success'] == true || response['success'] == 'true')) {
        debugPrint('✅ RECOVERY SESSION CREATED SUCCESSFULLY');

        if (Get.context != null) {
          ScaffoldMessenger.of(Get.context!).showSnackBar(
            const SnackBar(
              content: Text('Recovery session created successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
        // Reload sessions list before returning
        if (Get.isRegistered<AddNewSessionController>()) {
          final addNewSessionController = Get.find<AddNewSessionController>();
          await addNewSessionController.loadSessions();
        }
        Get.back();
      } else {
        debugPrint('❌ FAILED: ${response?['message']}');
        if (Get.context != null) {
          ScaffoldMessenger.of(Get.context!).showSnackBar(
            SnackBar(
              content: Text(response?['message'] ?? 'Failed to create session'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('❌ EXCEPTION: $e');
      if (Get.context != null) {
        ScaffoldMessenger.of(Get.context!).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      isLoading.value = false;
      debugPrint('🏁 END OF PROCESS');
    }
  }

  /// =====================
  /// HELPER: Map Competition Value
  /// =====================
  String _mapCompetitionValue(String competition) {
    final map = {
      'League': 'league',
      'Challenge game': 'challengeGame',
      'Championship': 'championship',
      'Cup': 'cup',
    };
    return map[competition] ?? competition.toLowerCase();
  }

  /// =====================
  /// CLEANUP
  /// =====================
  @override
  void onClose() {
    locationController.dispose();
    notesController.dispose();
    playerSelectionTextController.dispose();
    opponentTeamController.dispose();
    super.onClose();
  }
}
