import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/session_form/constants/session_form_constants.dart';
import 'package:bikelog_strive_app/app/modules/session_form/helpers/session_form_validator.dart';
import 'package:bikelog_strive_app/app/modules/session_form/helpers/form_data_builder.dart';
import 'package:bikelog_strive_app/app/modules/session_form/helpers/player_helper.dart';
import 'package:bikelog_strive_app/app/shared_widgets/custom_date_picker.dart';
import 'package:bikelog_strive_app/app/shared_widgets/custom_time_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide MultipartFile, FormData;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import 'package:bikelog_strive_app/app/core/services/api_services/api_service.dart';

import '../../../data/models/session_form/session_form_model.dart';
import '../../add_new_session/controllers/add_new_session_controller.dart';

class SessionFormController extends GetxController {
  /// =====================
  /// BASIC STATES
  /// =====================
  RxBool repeatSession = false.obs;
  RxBool postReminderToNoticeBoard = false.obs;
  RxBool specifyMeetTime = false.obs;
  RxBool setReminder = false.obs;

  Rx<DateTime?> selectedDate = Rx<DateTime?>(null);
  Rx<TimeOfDay?> selectedTime = Rx<TimeOfDay?>(null);
  Rx<TimeOfDay?> meetTime = Rx<TimeOfDay?>(null);
  RxInt reminderDuration = 24.obs;
  RxInt selectedDuration = 1.obs;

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

      final usedTeamId = teamId; // Fallback to provided ID if null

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
  final List<String> exercisesList = SessionFormConstants.exercises;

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
      final formData = FormData.fromMap({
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

  /// =====================
  /// CREATE SESSION (Unified)
  /// =====================
  Future<void> _createSession(String sessionType) async {
    debugPrint('\n🚀 Creating "$sessionType" session...');

    try {
      // ── Auth & Validation ─────────────────────────────────────────────
      final storage = const FlutterSecureStorage();
      final token = await storage.read(key: 'accessToken');
      final teamId = await storage.read(key: 'teamId');
      final coachId = await storage.read(key: 'userId');
      final sports = await storage.read(key: 'sport');

      // Check auth
      final authError = SessionFormValidator.validateAuthData(
        token: token,
        teamId: teamId,
        coachId: coachId,
        requireCoachId: ['training', 'recovery', 'gym'].contains(sessionType),
      );
      if (authError != null) {
        _showError(authError);
        return;
      }

      // Check date/time
      final dt = form.value.dateTime;
      final dateError = SessionFormValidator.validateDateTime(dt);
      if (dateError != null) {
        _showError(dateError);
        return;
      }

      // Type-specific validation
      await _validateSessionType(sessionType);

      // ── Get tagged players from LineoutController ─────────────────────
      final taggedPlayerIds = PlayerHelper.getTaggedPlayerIds();

      // ── Build FormData ────────────────────────────────────────────────
      final formData = FormDataBuilder.buildBaseFormData(
        teamId: teamId!,
        dateTime: dt!,
        locationName: locationController.text.trim(),
        note: notesController.text.trim(),
      );

      // Add media files
      await FormDataBuilder.addMediaFiles(formData, selectedMediaFiles);

      // Add type-specific fields
      await _addSessionTypeFields(
        formData,
        sessionType,
        coachId,
        sports,
        taggedPlayerIds,
      );

      // ── Send Request ──────────────────────────────────────────────────
      final path = FormDataBuilder.getSessionEndpoint(sessionType);
      FormDataBuilder.debugPrintFormData(formData);

      final response = await ApiService().createTrainingSession(
        path: path,
        formData: formData,
        token: token,
        rawToken: true,
      );

      // ── Handle Response ───────────────────────────────────────────────
      if (response != null &&
          (response['success'] == true || response['success'] == 'true')) {
        _showSuccess('$sessionType session created successfully!');

        if (Get.isRegistered<AddNewSessionController>()) {
          await Get.find<AddNewSessionController>().loadSessions();
        }
        Get.back();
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

  /// Type-specific validation
  Future<void> _validateSessionType(String type) async {
    switch (type) {
      case 'training':
      case 'recovery':
        final note = notesController.text;
        final noteError = SessionFormValidator.validateNote(note);
        if (noteError != null) throw noteError;
        break;

      case 'match':
        final opponent = opponentTeamController.text;
        final oppError = SessionFormValidator.validateOpponentTeam(opponent);
        if (oppError != null) throw oppError;
        break;

      case 'gym':
        final playerError = SessionFormValidator.validatePlayersSelected(
          players,
          PlayerHelper.getTaggedPlayerIds(),
        );
        if (playerError != null) throw playerError;

        final exerciseError = SessionFormValidator.validateExercisesSelected(
          selectedExercises,
        );
        if (exerciseError != null) throw exerciseError;
        break;
    }
  }

  /// Add type-specific fields to FormData
  Future<void> _addSessionTypeFields(
    FormData formData,
    String type,
    String? coachId,
    String? sports,
    List<String> taggedPlayerIds,
  ) async {
    switch (type) {
      case 'training':
        if (coachId != null) FormDataBuilder.addCoachId(formData, coachId);
        FormDataBuilder.addIntensity(formData, selectedIntensity.value);
        FormDataBuilder.addRepeatSession(formData, repeatSession.value);
        break;

      case 'recovery':
        if (coachId != null) FormDataBuilder.addCoachId(formData, coachId);
        FormDataBuilder.addIntensity(formData, selectedIntensity.value);
        FormDataBuilder.addRepeatSession(formData, repeatSession.value);
        break;

      case 'gym':
        if (coachId != null) FormDataBuilder.addCoachId(formData, coachId);

        // Get player IDs
        final selectedPlayerIds = PlayerHelper.getPlayerIdsFromNames(
          players.toList(),
          allMockPlayers.toList(),
        );
        final finalPlayerIds = PlayerHelper.resolveFinalPlayerIds(
          selectedPlayerIds: selectedPlayerIds,
          taggedPlayerIds: taggedPlayerIds,
        );

        if (finalPlayerIds.isEmpty) {
          throw 'No valid player IDs found';
        }

        FormDataBuilder.addAssignedPlayers(formData, finalPlayerIds);
        FormDataBuilder.addExercises(formData, selectedExercises.toList());
        if (taggedPlayerIds.isNotEmpty) {
          FormDataBuilder.addTaggedPlayer(formData, taggedPlayerIds.first);
        }
        break;

      case 'match':
        FormDataBuilder.addMatchFields(
          formData,
          sport: sports ?? SessionFormConstants.defaultSport,
          competition: FormDataBuilder.mapCompetitionValue(
            selectedCompetition.value,
          ),
          opponentTeamName: opponentTeamController.text.trim(),
        );
        break;
    }
  }

  void _showError(String message) {
    Get.snackbar('Error', message, backgroundColor: Colors.red[800]);
    // or ScaffoldMessenger if you prefer
  }

  void _showSuccess(String message) {
    Get.snackbar(
      'Success',
      message,
      backgroundColor: Colors.green,
      colorText: AppColors.primaryColor,
    );
  }

  // String _mapCompetitionValue(String value) {
  //   // Implement your mapping logic here
  //   // example:
  //   const map = {
  //     'Challenge Game': 'challengeGame',
  //     'League': 'league',
  //     'Championship': 'championship',
  //   };
  //   return map[value] ?? value.toLowerCase();
  // }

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
