import 'dart:convert';
import 'package:bikelog_strive_app/app/modules/session_form/constants/session_form_constants.dart';
import 'package:bikelog_strive_app/app/core/urls/urls.dart';
import 'package:bikelog_strive_app/app/data/models/team/team_members_response_model.dart';
import 'package:bikelog_strive_app/app/shared_widgets/custom_date_picker.dart';
import 'package:bikelog_strive_app/app/shared_widgets/custom_time_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide MultipartFile;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import 'package:dio/dio.dart' as dio_pkg show FormData;
import 'package:bikelog_strive_app/app/core/services/api_services/api_service.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../../data/models/session_form/session_form_model.dart';
import '../../add_new_session/controllers/add_new_session_controller.dart';

class SessionFormController extends GetxController {
  /// =====================
  /// API & STORAGE
  /// =====================
  final ApiService _api = ApiService();
  final storage = const FlutterSecureStorage();

  /// =====================
  /// BASIC STATES
  /// =====================
  RxBool repeatSession = false.obs;
  RxList<DateTime> repeatDates = <DateTime>[].obs;
  RxBool postReminderToNoticeBoard = false.obs;
  RxBool specifyMeetTime = false.obs;
  RxBool setReminder = false.obs;

  Rx<DateTime?> selectedDate = Rx<DateTime?>(null);
  Rx<TimeOfDay?> selectedTime = Rx<TimeOfDay?>(null);
  Rx<TimeOfDay?> meetTime = Rx<TimeOfDay?>(null);
  RxInt reminderDuration = 24.obs;
  RxInt selectedDuration = 5.obs;
  var selectedSport = 'gaelic'.obs;

  final form = SessionFormModel().obs;

  final locationController = TextEditingController();
  final notesController = TextEditingController();
  final playerSelectionTextController = TextEditingController();
  final opponentTeamController = TextEditingController();

  RxBool isLoading = false.obs;

  /// =====================
  /// FORM VALIDATION ERRORS
  /// =====================
  RxString dateTimeError = ''.obs;
  RxString durationError = ''.obs;
  RxString intensityError = ''.obs;
  RxString noteError = ''.obs;
  RxString playersError = ''.obs;
  RxString locationError = ''.obs;
  RxString opponentError = ''.obs;
  RxString competitionError = ''.obs;

  /// =====================
  /// SESSION TYPE
  /// =====================
  var selectedSessionType = 'Training'.obs; // Changed from 'TRAINING' to 'Training'
  final List<String> sessionTypes = SessionFormConstants.sessionTypes;

  var strengthSessionType = 'Select Type'.obs;
  var customGymType = ''.obs;
  final List<String> gymCategories = SessionFormConstants.gymCategories;

  /// =====================
  /// INTENSITY
  /// =====================
  var selectedIntensity = 'Selected Intensity (optional)'.obs;
  final List<String> intensity = SessionFormConstants.intensityLevels;

  /// =====================
  /// MEMBER & COMPETITION
  /// =====================
  var selectedMember = 'Coach'.obs;
  final List<String> members = SessionFormConstants.teamMembers;

  var selectedCompetition = 'League'.obs;
  final List<String> competitions = SessionFormConstants.competitions;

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

  void togglePlayerSelection(String userId) {
    if (players.contains(userId)) {
      players.remove(userId);
    } else {
      players.add(userId);
      final player = allMockPlayers.firstWhere(
        (element) => element['userId'] == userId,
        orElse: () => {},
      );
      if (player.isNotEmpty) {
        debugPrint('✅ Selected Player: ${player['position']} ($userId)');
      }
    }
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

      if (teamId == null || teamId.isEmpty) {
        debugPrint('❌ Team ID not found in storage');
        return;
      }

      debugPrint('📤 Fetching team members for teamId: $teamId');

      final response = await _api.get<Map<String, dynamic>>(
        path: Urls.getTeamMembers(teamId),
      );

      debugPrint('📥 Team members response: $response');

      if (response != null && response['success'] == true) {
        final teamResponse = TeamMemberResponse.fromJson(response);
        allMockPlayers.clear();

        // Filter: Only show approved players (not coaches)
        for (var member in teamResponse.data.members) {
          if (member.status == 'approved' && member.userId.role == 'player') {
            final fullName = member.fullName;
            final position = member.position ?? '';
            final userId = member.userId.id;
            final status = member.status;

            allMockPlayers.add({
              'userId': userId,
              'name': fullName,
              'position': position,
              'status': status,
              'email': member.userId.email,
              'role': member.userId.role,
              'id': userId,
            });

            debugPrint(
              '✅ Added player: $fullName (${position.isEmpty ? 'No position' : position})',
            );
          }
        }

        debugPrint('✅ Loaded ${allMockPlayers.length} approved players');
      }
    } catch (e) {
      debugPrint('❌ Error fetching team members: $e');
    }
  }

  /// =====================
  /// EXERCISES
  /// =====================
  final RxList<String> selectedExercises = <String>[].obs;
  final List<String> exercisesList = SessionFormConstants.exercises;

  void toggleExercise(String exercise) {
    if (selectedExercises.contains(exercise)) {
      selectedExercises.remove(exercise);
    } else {
      selectedExercises.add(exercise);
    }
  }

  /// =====================
  /// DATE & TIME
  /// =====================
  Future<void> pickDateTime(BuildContext context) async {
    final now = DateTime.now();

    final date = await showDialog<DateTime>(
      context: context,
      builder: (BuildContext context) {
        return CustomDatePicker(
          initialDate: form.value.dateTime ?? now,
          firstDate: DateTime(2020),
          lastDate: DateTime(2035),
        );
      },
    );
    if (date == null) return;

    if (!context.mounted) return;

    final time = await showDialog<TimeOfDay>(
      context: context,
      builder: (BuildContext context) {
        return CustomTimePicker(
          initialTime: TimeOfDay.fromDateTime(form.value.dateTime ?? now),
        );
      },
    );
    if (time == null) return;

    final combined = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    selectedDate.value = date;
    selectedTime.value = time;
    form.update((f) => f?.dateTime = combined);
  }

  /// =====================
  /// REPEAT SESSION - MULTI DATE PICKER
  /// =====================
  /// =====================
  /// REPEAT SESSION - DATE PICKER
  /// =====================
  Future<void> pickRepeatDate(BuildContext context) async {
    final now = DateTime.now();
    final date = await showDialog<DateTime>(
      context: context,
      builder: (BuildContext context) {
        return CustomDatePicker(
          initialDate: selectedDate.value ?? now,
          firstDate: DateTime(2020),
          lastDate: DateTime(2035),
        );
      },
    );
    if (date == null) return;

    if (!repeatDates.contains(date)) {
      repeatDates.add(date);
      repeatDates.sort();
    }
  }

  void removeRepeatDate(DateTime date) {
    repeatDates.remove(date);
  }

  void clearRepeatDates() {
    repeatDates.clear();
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
  // Media files variable to store multiple selected media
  RxList<XFile> selectedMediaFiles = <XFile>[].obs;

  /// image picker method - for both photos and videos (multiple files)
  Future<void> pickFiles() async {
    try {
      final ImagePicker picker = ImagePicker();

      // Show bottom sheet to choose between photo or video
      await showModalBottomSheet(
        context: Get.context!,
        builder: (BuildContext context) {
          return SafeArea(
            child: Wrap(
              children: [
                ListTile(
                  leading: const Icon(Icons.photo_library),
                  title: const Text('Pick Images from Gallery'),
                  onTap: () async {
                    Get.back();
                    final List<XFile> images = await picker.pickMultiImage();
                    if (images.isNotEmpty) {
                      _addSelectedMedia(images);
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.videocam),
                  title: const Text('Pick Video from Gallery'),
                  onTap: () async {
                    Get.back();
                    final XFile? video = await picker.pickVideo(
                      source: ImageSource.gallery,
                    );
                    if (video != null) {
                      _addSelectedMedia([video]);
                    }
                  },
                ),
              ],
            ),
          );
        },
      );
    } catch (e) {
      debugPrint('Error picking media: $e');
    }
  }

  void _addSelectedMedia(List<XFile> media) {
    selectedMediaFiles.addAll(media);
    for (var file in media) {
      debugPrint('Added media: ${file.name} (${file.path})');
    }
  }

  void removeMediaFile(int index) {
    if (index >= 0 && index < selectedMediaFiles.length) {
      debugPrint('Removed media: ${selectedMediaFiles[index].name}');
      selectedMediaFiles.removeAt(index);
    }
  }

  void clearAllMedia() {
    selectedMediaFiles.clear();
    debugPrint('Cleared all media files');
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
      final formData = dio_pkg.FormData.fromMap({
        'teamId': teamId,
        'coachId': coachId,
        'dateTime': dateTime.toIso8601String(),
        'note': note,
        'locationName': locationName,
        'intensity': intensity,
        // 'location': null, // Optional
      });

      // Add all selected media files
      for (var mediaFile in selectedMediaFiles) {
        formData.files.add(
          MapEntry(
            'media',
            await MultipartFile.fromFile(
              mediaFile.path,
              filename: mediaFile.name,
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
    update();

    try {
      // Route to specific session type handler
      switch (selectedSessionType.value) {
        case 'Match':
          await _createSession('match');
          break;
        case 'Recovery':
          await _createSession('recovery');
          break;
        case 'GYM':
          await _createSession('gym');
          break;
        default:
          await _createSession('training');
      }
    } catch (e) {
      debugPrint('❌ Error: $e');
      _showError('An error occurred: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _createSession(String sessionType) async {
    debugPrint('\n🚀 Creating "$sessionType" session...');

    try {
      // ── Auth & Validation ─────────────────────────────────────────────
      final storage = const FlutterSecureStorage();
      final token = await storage.read(key: 'accessToken');
      final teamId = await storage.read(key: 'teamId');

      // Check auth
      if (token == null || token.isEmpty) {
        _showError('Authorization token not found');
        return;
      }
      if (teamId == null || teamId.isEmpty) {
        _showError('Team ID not found');
        return;
      }

      // Check date/time
      if (selectedDate.value == null || selectedTime.value == null) {
        dateTimeError.value = '* Date & Time is required';
        _showError('Please select date and time');
        return;
      }

      // Validate players
      if (players.isEmpty) {
        playersError.value = '* Select at least one player';
        _showError('Please select at least one player');
        return;
      }

      // Validate note (minimum 10 characters)
      final note = notesController.text.trim();
      if (note.isEmpty) {
        noteError.value = '* Note is required';
        _showError('Please add a note for this session');
        return;
      }
      if (note.length < 10) {
        noteError.value = '* Note must be at least 10 characters long';
        _showError('Note must be at least 10 characters long');
        return;
      }

      // For match sessions, validate opponent and meetAt time
      if (sessionType == 'match') {
        if (opponentTeamController.text.trim().isEmpty) {
          opponentError.value = '* Opponent team name is required';
          _showError('Please enter opponent team name');
          return;
        }
        if (meetTime.value == null) {
          _showError('Please select meet time');
          return;
        }
      }

      // ── Build session data ────────────────────────────────────────────
      final sessionDateTime = DateTime(
        selectedDate.value!.year,
        selectedDate.value!.month,
        selectedDate.value!.day,
        selectedTime.value!.hour,
        selectedTime.value!.minute,
      ).toUtc();

      // Handle Match Sessions Separately
      if (sessionType == 'match') {
        final meetDateTime = DateTime(
          selectedDate.value!.year,
          selectedDate.value!.month,
          selectedDate.value!.day,
          meetTime.value!.hour,
          meetTime.value!.minute,
        ).toUtc();

        final matchData = {
          'teamId': teamId,
          'sport': selectedSport.value,
          'competition':
              SessionFormConstants.competitionMap[selectedCompetition.value] ??
              'league',
          'opponentTeamName': opponentTeamController.text.trim(),
          'assignPlayers': players.toList(),
          'datetime': sessionDateTime.toIso8601String(),
          'meetAt': meetDateTime.toIso8601String(),
          'location': {'lat': 40.7128, 'lng': 120.456},
          'locationName': locationController.text.trim(),
          'note': notesController.text.trim(),
          'isReminder': setReminder.value,
        };

        debugPrint('📤 Match session data: $matchData');

        // Send as FormData with 'data' field containing JSON string
        var formData = dio_pkg.FormData.fromMap({
          'data': jsonEncode(matchData),
        });

        var headers = {'Authorization': token};

        var dio = Dio();
        try {
          final response = await dio.request(
            'http://76.13.22.47:5000/api/v1/matchSession',
            options: Options(
              method: 'POST',
              headers: headers,
              validateStatus: (status) => true,
            ),
            data: formData,
          );

          debugPrint('📥 Response status: ${response.statusCode}');
          debugPrint('📥 Response data: ${response.data}');

          if (response.statusCode == 200 || response.statusCode == 201) {
            debugPrint('✅ Match session created successfully!');
            _clearSessionForm();
            _showSuccess('Match session created successfully!');
            await Future.delayed(const Duration(milliseconds: 500));
            if (Get.isRegistered<AddNewSessionController>()) {
              await Get.find<AddNewSessionController>().loadSessions();
            }
            if (Get.isDialogOpen ?? false) {
              Get.back();
            }
            if (Get.currentRoute != '/') {
              Get.back();
            }
          } else {
            debugPrint('\n❌ API ERROR:');
            debugPrint('Status Code: ${response.statusCode}');
            debugPrint('Full Response: ${response.data}');
            debugPrint('Response Headers: ${response.headers}');
            debugPrint('-----------------------------------\n');

            final errorMsg =
                response.data?['message'] ??
                response.statusMessage ??
                'Unknown error';
            _showError('Error ${response.statusCode}: $errorMsg');
          }
        } catch (e, stackTrace) {
          debugPrint('\n❌ NETWORK ERROR:');
          debugPrint('Error: $e');
          debugPrint('StackTrace: $stackTrace');
          debugPrint('-----------------------------------\n');
          _showError('Network error: $e');
        }
        return;
      }

      // ── Map intensity to valid API values (for non-match sessions)
      String intensityValue = selectedIntensity.value.toLowerCase();
      if (!['hard', 'medium', 'light'].contains(intensityValue)) {
        intensityValue = 'medium'; // Default to medium if invalid
      }

      final sessionData = {
        'teamId': teamId,
        'type': sessionType,
        'datetime': sessionDateTime.toIso8601String(),
        'durationInMinutes': selectedDuration.value,
        'assignPlayers': players.toList(),
        'intensity': intensityValue,
        'location': {'lat': 40.7128, 'lng': 120.456},
        'locationName': locationController.text.trim(),
        'note': notesController.text.trim(),
        'isReminder': setReminder.value,
        'isRepeat': repeatSession.value && repeatDates.isNotEmpty,
        if (repeatSession.value && repeatDates.isNotEmpty)
          'repeatDates': repeatDates
              .map(
                (date) => DateTime(
                  date.year,
                  date.month,
                  date.day,
                  selectedTime.value!.hour,
                  selectedTime.value!.minute,
                ).toUtc().toIso8601String(),
              )
              .toList(),
        if (sessionType == 'gym') 'subType': selectedExercises.join(','),
      };

      debugPrint('📤 Session data: $sessionData');

      // ── Build FormData ────────────────────────────────────────────────
      final formData = dio_pkg.FormData.fromMap({
        'data': jsonEncode(sessionData),
      });

      // Add media files if any
      if (selectedMediaFiles.isNotEmpty) {
        for (var i = 0; i < selectedMediaFiles.length; i++) {
          final file = selectedMediaFiles[i];
          final multipartFile = await MultipartFile.fromFile(
            file.path,
            filename: file.name,
          );
          formData.files.add(MapEntry('media', multipartFile));
        }
      }

      // ── Send Request ──────────────────────────────────────────────────
      final response = await _api.post<Map<String, dynamic>>(
        path: '/sessions',
        data: formData,
      );

      debugPrint('📥 Response: $response');

      // ── Handle Response ───────────────────────────────────────────────
      if (response != null &&
          (response['success'] == true || response['success'] == 'true')) {
        debugPrint('✅ Session created successfully!');

        // Clear form first
        _clearSessionForm();

        // Show success message
        _showSuccess('$sessionType session created successfully!');

        // Wait a moment to show the toast
        await Future.delayed(const Duration(milliseconds: 500));

        // Reload sessions if controller exists
        if (Get.isRegistered<AddNewSessionController>()) {
          await Get.find<AddNewSessionController>().loadSessions();
        }

        // Go back
        if (Get.isDialogOpen ?? false) {
          Get.back(); // Close dialog if open
        }
        if (Get.currentRoute != '/') {
          Get.back(); // Go back to previous screen
        }
      } else {
        _showError(
          response?['message'] ?? 'Failed to create $sessionType session',
        );
      }
    } catch (e, stack) {
      debugPrint('❌ Error: $e\n$stack');
      _showError('An error occurred');
    }
  }

  void _clearSessionForm() {
    // Clear all form fields
    selectedDate.value = null;
    selectedTime.value = null;
    selectedDuration.value = 5;
    selectedIntensity.value = 'Medium';
    locationController.clear();
    notesController.clear();
    playerSelectionTextController.clear();
    opponentTeamController.clear();

    // Clear session-specific data
    players.clear();
    selectedExercises.clear();
    selectedMediaFiles.clear();
    repeatSession.value = false;
    repeatDates.clear();
    selectedCompetition.value = 'League';
    setReminder.value = false;

    debugPrint('🧹 Form cleared');
  }

  void _showError(String message) {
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

  void _showSuccess(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 3,
      backgroundColor: const Color(0xFF81C784), // Warm/light green
      textColor: Colors.white,
      fontSize: 14.0,
    );
  }

  @override
  void onClose() {
    locationController.dispose();
    notesController.dispose();
    playerSelectionTextController.dispose();
    opponentTeamController.dispose();
    super.onClose();
  }
}
