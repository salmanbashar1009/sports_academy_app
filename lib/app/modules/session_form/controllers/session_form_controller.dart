import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide MultipartFile;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image_picker/image_picker.dart';

import '../../../data/models/session_form/session_form_model.dart';
import '../../add_new_session/controllers/add_new_session_controller.dart';
import '../models/session_form_state.dart';
import '../helpers/session_form_validators.dart';
import '../helpers/session_form_data_builder.dart';
import '../helpers/session_form_api_service.dart';
import '../../../shared_widgets/custom_date_picker.dart';
import '../../../shared_widgets/custom_time_picker.dart';
import '../../home/coach/controllers/home_controller.dart';
import '../../home/player/controllers/player_controller.dart';
import '../../sports/match/controllers/match_controller.dart';

class SessionFormController extends GetxController {
  // ==================== DEPENDENCIES ====================
  final storage = const FlutterSecureStorage();
  final _apiService = SessionFormApiService();
  final form = SessionFormModel().obs;

  // ==================== STATE MANAGEMENT ====================
  final state = SessionFormState();

  // ==================== TEXT CONTROLLERS ====================
  final locationController = TextEditingController();
  final notesController = TextEditingController();
  final playerSelectionTextController = TextEditingController();
  final opponentTeamController = TextEditingController();

  // ==================== GETTERS FOR EASY ACCESS ====================
  bool get isLoading => state.isLoading.value;
  List<String> get players => state.players;
  List<Map<String, dynamic>> get allMockPlayers => state.allMockPlayers;

  // Session Type & Member Getters
  Rx<String> get selectedSessionType => state.selectedSessionType;
  Rx<String> get selectedMember => state.selectedMember;
  Rx<String> get strengthSessionType => state.strengthSessionType;
  Rx<String> get customGymType => state.customGymType;
  Rx<String> get selectedIntensity => state.selectedIntensity;
  Rx<String> get selectedCompetition => state.selectedCompetition;
  Rx<String> get selectedSport => state.selectedSport;
  RxInt get selectedDuration => state.selectedDuration;
  RxInt get reminderDuration => state.reminderDuration;
  Rx<DateTime?> get selectedDate => state.selectedDate;
  Rx<TimeOfDay?> get selectedTime => state.selectedTime;
  Rx<TimeOfDay?> get meetTime => state.meetTime;

  // Boolean Getters
  RxBool get repeatSession => state.repeatSession;
  RxBool get setReminder => state.setReminder;
  RxBool get specifyMeetTime => state.specifyMeetTime;
  RxBool get postReminderToNoticeBoard => state.postReminderToNoticeBoard;

  // List Getters
  RxList<DateTime> get repeatDates => state.repeatDates;
  RxList<String> get selectedExercises => state.selectedExercises;
  RxList<XFile> get selectedMediaFiles => state.selectedMediaFiles;

  // Error Getters
  RxString get dateTimeError => state.dateTimeError;
  RxString get durationError => state.durationError;
  RxString get intensityError => state.intensityError;
  RxString get noteError => state.noteError;
  RxString get playersError => state.playersError;
  RxString get locationError => state.locationError;
  RxString get opponentError => state.opponentError;
  RxString get competitionError => state.competitionError;

  // Static Dropdown Lists
  List<String> get sessionTypes => state.sessionTypes;
  List<String> get gymCategories => state.gymCategories;
  List<String> get intensity => state.intensity;
  List<String> get members => state.members;
  List<String> get competitions => state.competitions;
  List<String> get exercisesList => state.exercisesList;
  List<String> get opponentNames => state.opponentTeams
      .map((t) => (t['teamName'] ?? '').toString())
      .where((name) => name.isNotEmpty)
      .toList();

  @override
  void onInit() {
    super.onInit();
    _initializeData();
  }

  Future<void> _initializeData() async {
    await fetchTeamMembers();
    await fetchOpponentTeams();
  }

  // ==================== TEAM MEMBERS ====================
  Future<void> fetchTeamMembers() async {
    try {
      String? teamId = await storage.read(key: 'teamId');
      final token = await storage.read(key: 'accessToken');
      final userSport = await storage.read(key: 'sport');

      if (userSport != null && userSport.isNotEmpty) {
        state.selectedSport.value = userSport.toLowerCase();
      }

      if (teamId == null || teamId.isEmpty) {
        String? myCreatedTeamsString = await storage.read(
          key: 'myCreatedTeams',
        );
        if (myCreatedTeamsString != null && myCreatedTeamsString.isNotEmpty) {
          try {
            List<dynamic> teamIds = jsonDecode(myCreatedTeamsString);
            if (teamIds.isNotEmpty) {
              teamId = teamIds[0].toString();
            }
          } catch (e) {
            debugPrint('❌ Error parsing teamIds: $e');
          }
        }
      }

      if (teamId == null || teamId.isEmpty) {
        debugPrint('❌ Team ID not found');
        return;
      }

      final members = await _apiService.fetchTeamMembers(teamId, token);

      debugPrint('🔹 Raw members from API: $members');

      final approvedMembers = members.where((m) {
        final status = (m['status'] ?? '').toString().toLowerCase();
        // Only include explicitly approved members
        final isApproved = status == 'approved' || status == 'approve';
        debugPrint(
          '🔍 Player status check: $status -> isApproved: $isApproved',
        );
        return isApproved;
      }).toList();

      debugPrint(
        '✅ Found ${approvedMembers.length} approved members out of ${members.length} total',
      );

      final processedPlayers = approvedMembers.map((m) {
        debugPrint('🔍 Processing member: $m');

        if (m.containsKey('userId') && m['userId'] is Map<String, dynamic>) {
          final userData = m['userId'] as Map<String, dynamic>;
          final playerId = userData['_id'] ?? '';
          debugPrint('  → userId is nested Map, extracted _id: $playerId');
          return {
            'userId': playerId,
            'name':
                '${userData['firstName'] ?? ''} ${userData['lastName'] ?? ''}'
                    .trim(),
            'position': userData['position'] ?? m['position'] ?? '',
            'status': (m['status'] ?? '').toString().toLowerCase(),
          };
        } else {
          final playerId =
              (m['_id'] ?? (m['userId'] is String ? m['userId'] : ''))
                  .toString();
          debugPrint('  → userId is direct, extracted id: $playerId');
          return {
            'userId': playerId,
            'name':
                (m['name'] ?? '${m['firstName'] ?? ''} ${m['lastName'] ?? ''}')
                    .toString()
                    .trim(),
            'position': (m['position'] ?? '').toString(),
            'status': (m['status'] ?? '').toString().toLowerCase(),
          };
        }
      }).toList();

      debugPrint(
        '📋 Processed ${processedPlayers.length} approved players for selection',
      );
      debugPrint('🔹 Processed players: $processedPlayers');
      state.allMockPlayers.assignAll(processedPlayers);
    } catch (e) {
      debugPrint('❌ Error: $e');
    }
  }

  // ==================== OPPONENT TEAMS ====================
  Future<void> fetchOpponentTeams() async {
    try {
      String? teamId = await storage.read(key: 'teamId');
      if (teamId == null || teamId.isEmpty) {
        // Fallback for admin
        String? myCreatedTeamsString = await storage.read(
          key: 'myCreatedTeams',
        );
        if (myCreatedTeamsString != null && myCreatedTeamsString.isNotEmpty) {
          try {
            List<dynamic> teamIds = jsonDecode(myCreatedTeamsString);
            if (teamIds.isNotEmpty) teamId = teamIds[0].toString();
          } catch (_) {}
        }
      }

      if (teamId == null || teamId.isEmpty) return;

      final allTeams = await _apiService.fetchOpponentTeams(teamId);
      final sport = state.selectedSport.value.toLowerCase();

      // Filter: Match sport AND exclude own team
      final filteredTeams = allTeams.where((t) {
        final tSport = (t['sport'] ?? '').toString().toLowerCase();
        final tId = (t['_id'] ?? t['id'] ?? '').toString();

        return tSport == sport && tId != teamId;
      }).toList();

      state.opponentTeams.assignAll(filteredTeams);

      if (filteredTeams.isNotEmpty && state.selectedOpponent.value.isEmpty) {
        // Option to pre-select or keep as 'Select Opponent'
      }
    } catch (e) {
      debugPrint('❌ Error fetching opponent teams: $e');
    }
  }

  // ==================== PLAYER MANAGEMENT ====================
  void togglePlayerSelection(String userId) {
    if (userId.isEmpty) return;
    if (state.players.contains(userId)) {
      state.players.remove(userId);
    } else {
      state.players.add(userId);
    }
  }

  void removePlayer(String userId) {
    state.players.remove(userId);
  }

  // ==================== EXERCISE MANAGEMENT ====================
  void toggleExercise(String exercise) {
    if (state.selectedExercises.contains(exercise)) {
      state.selectedExercises.remove(exercise);
    } else {
      state.selectedExercises.add(exercise);
    }
  }

  // ==================== MEDIA MANAGEMENT ====================
  Future<void> pickFiles() async {
    try {
      final picker = ImagePicker();
      await showModalBottomSheet(
        context: Get.context!,
        builder: (context) => SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Pick Images from Gallery'),
                onTap: () async {
                  Get.back();
                  final images = await picker.pickMultiImage();
                  state.selectedMediaFiles.addAll(images);
                },
              ),
              ListTile(
                leading: const Icon(Icons.videocam),
                title: const Text('Pick Video from Gallery'),
                onTap: () async {
                  Get.back();
                  final video = await picker.pickVideo(
                    source: ImageSource.gallery,
                  );
                  if (video != null) {
                    state.selectedMediaFiles.add(video);
                  }
                },
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      debugPrint('Error picking media: $e');
    }
  }

  void removeMediaFile(int index) {
    if (index >= 0 && index < state.selectedMediaFiles.length) {
      state.selectedMediaFiles.removeAt(index);
    }
  }

  void clearAllMedia() {
    state.selectedMediaFiles.clear();
  }

  // ==================== DATE & TIME PICKING ====================
  Future<void> pickDateTime(BuildContext context) async {
    final now = DateTime.now();

    final date = await showDialog<DateTime>(
      context: context,
      builder: (context) => CustomDatePicker(
        initialDate: form.value.dateTime ?? now,
        firstDate: DateTime(2020),
        lastDate: DateTime(2035),
      ),
    );
    if (date == null) return;

    if (!context.mounted) return;

    final time = await showDialog<TimeOfDay>(
      context: context,
      builder: (context) => CustomTimePicker(
        initialTime: TimeOfDay.fromDateTime(form.value.dateTime ?? now),
      ),
    );
    if (time == null) return;

    final combined = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    state.selectedDate.value = date;
    state.selectedTime.value = time;
    form.update((f) => f?.dateTime = combined);
  }

  Future<void> pickRepeatDate(BuildContext context) async {
    final now = DateTime.now();
    final date = await showDialog<DateTime>(
      context: context,
      builder: (context) => CustomDatePicker(
        initialDate: state.selectedDate.value ?? now,
        firstDate: DateTime(2020),
        lastDate: DateTime(2035),
      ),
    );
    if (date == null) return;

    if (!state.repeatDates.contains(date)) {
      state.repeatDates.add(date);
      state.repeatDates.sort();
    }
  }

  void removeRepeatDate(DateTime date) => state.repeatDates.remove(date);
  void clearRepeatDates() => state.repeatDates.clear();

  // ==================== FORM SUBMISSION ====================
  Future<void> submitTrainingSession() async {
    state.isLoading.value = true;

    try {
      final validationError = SessionFormValidators.validateSessionSubmission(
        selectedDate: state.selectedDate.value,
        selectedTime: state.selectedTime.value,
        players: state.players,
        note: notesController.text,
        sessionType: state.selectedSessionType.value,
        opponentTeam: opponentTeamController.text,
        meetTime: state.meetTime.value,
      );

      if (validationError != null) {
        SessionFormValidators.showError(validationError);
        state.isLoading.value = false;
        return;
      }

      final token = await storage.read(key: 'accessToken');
      if (token == null || token.isEmpty) {
        SessionFormValidators.showError('Authorization token not found');
        state.isLoading.value = false;
        return;
      }

      final sessionType = state.selectedSessionType.value.toLowerCase();

      if (sessionType == 'match') {
        await _submitMatchSession(token);
      } else {
        await _submitTrainingSession(token, sessionType);
      }
    } finally {
      state.isLoading.value = false;
    }
  }

  Future<void> _submitMatchSession(String token) async {
    final teamId = await storage.read(key: 'teamId');
    if (teamId == null) return;

    // Filter only approved players - ensure we're only sending approved player IDs
    final approvedPlayerIds = state.players.where((userId) {
      final player = allMockPlayers.firstWhere(
        (p) => p['userId'] == userId,
        orElse: () => {},
      );
      if (player.isNotEmpty) {
        final status = (player['status'] ?? '').toString().toLowerCase();
        final isApproved = status == 'approved' || status == 'approve';
        debugPrint(
          '🔍 Match - Player $userId: status=$status, approved=$isApproved',
        );
        return isApproved;
      }
      debugPrint('🔍 Match - Player $userId: NOT FOUND in approved list!');
      return false;
    }).toList();

    debugPrint('📋 Match - Selected players: ${state.players}');
    debugPrint('✅ Match - Approved players being sent: $approvedPlayerIds');
    if (approvedPlayerIds.length != state.players.length) {
      debugPrint(
        '⚠️ WARNING: ${state.players.length - approvedPlayerIds.length} unapproved players were filtered out!',
      );
    }

    final matchData = SessionFormDataBuilder.buildMatchSessionData(
      teamId: teamId,
      sport: state.selectedSport.value,
      competition: SessionFormDataBuilder.getCompetitionValue(
        state.selectedCompetition.value,
      ),
      opponentTeamName: opponentTeamController.text.trim(),
      assignPlayers: approvedPlayerIds, // Send only approved players
      sessionDateTime: _buildDateTime(
        state.selectedDate.value!,
        state.selectedTime.value!,
      ),
      meetDateTime: state.meetTime.value != null
          ? _buildDateTime(state.selectedDate.value!, state.meetTime.value!)
          : null, // Truly optional - send null if not specified
      locationName: locationController.text.trim(),
      note: notesController.text.trim(),
      isReminder: state.setReminder.value,
    );

    final formDataJson = SessionFormDataBuilder.matchDataToFormDataJson(
      matchData,
    );
    final success = await _apiService.createMatchSession(
      token: token,
      formDataJson: formDataJson,
    );

    if (success) {
      _handleSessionSuccess();
    }
  }

  Future<void> _submitTrainingSession(String token, String sessionType) async {
    final teamId = await storage.read(key: 'teamId');
    if (teamId == null) return;

    final intensity = SessionFormValidators.getValidIntensity(
      state.selectedIntensity.value,
    );

    // Filter only approved players - ensure we're only sending approved player IDs
    final approvedPlayerIds = state.players.where((userId) {
      final player = allMockPlayers.firstWhere(
        (p) => p['userId'] == userId,
        orElse: () => {},
      );
      if (player.isNotEmpty) {
        final status = (player['status'] ?? '').toString().toLowerCase();
        final isApproved = status == 'approved' || status == 'approve';
        debugPrint(
          '🔍 Training - Player $userId: status=$status, approved=$isApproved',
        );
        return isApproved;
      }
      debugPrint('🔍 Training - Player $userId: NOT FOUND in approved list!');
      return false;
    }).toList();

    debugPrint('📋 Training - Selected players: ${state.players.length}');
    debugPrint(
      '✅ Training - Approved players being sent: ${approvedPlayerIds.length}',
    );
    if (approvedPlayerIds.length != state.players.length) {
      debugPrint(
        '⚠️ WARNING: ${state.players.length - approvedPlayerIds.length} unapproved players were filtered out!',
      );
    }

    final sessionData = SessionFormDataBuilder.buildSessionData(
      teamId: teamId,
      type: sessionType,
      sessionDateTime: _buildDateTime(
        state.selectedDate.value!,
        state.selectedTime.value!,
      ),
      durationInMinutes: state.selectedDuration.value,
      assignPlayers: approvedPlayerIds, // Send only approved players
      intensity: intensity,
      locationName: locationController.text.trim(),
      note: notesController.text.trim(),
      isReminder: state.setReminder.value,
      isRepeat: state.repeatSession.value && state.repeatDates.isNotEmpty,
      repeatDates: state.repeatDates.toList(),
      subType: sessionType == 'gym' ? state.selectedExercises.join(',') : null,
    );

    final formDataJson = SessionFormDataBuilder.sessionDataToFormDataJson(
      sessionData,
    );

    final success = await _apiService.createSession(
      token: token,
      formDataJson: formDataJson,
    );

    if (success) {
      _handleSessionSuccess();
    }
  }

  DateTime _buildDateTime(DateTime date, TimeOfDay time) {
    return DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    ).toUtc();
  }

  Future<void> _handleSessionSuccess() async {
    SessionFormValidators.showSuccess('Session created successfully!');
    state.reset();
    _clearControllers();

    await Future.delayed(const Duration(milliseconds: 500));

    if (Get.isRegistered<AddNewSessionController>()) {
      await Get.find<AddNewSessionController>().loadSessions();
    }

    // Refresh Home screen sessions (for Coach)
    if (Get.isRegistered<HomeController>()) {
      await Get.find<HomeController>().fetchMatchSessions();
    }

    // Refresh Home screen sessions (for Player)
    if (Get.isRegistered<PlayerController>()) {
      await Get.find<PlayerController>().fetchAllSessions();
    }

    // Refresh Match stats and lists
    if (Get.isRegistered<MatchController>()) {
      final matchController = Get.find<MatchController>();
      await matchController.fetchMatchAnalytics();
      await matchController.fetchUpcomingMatches();
    }

    if (Get.isDialogOpen ?? false) Get.back();
    if (Get.currentRoute != '/') Get.back();
  }

  void _clearControllers() {
    locationController.clear();
    notesController.clear();
    playerSelectionTextController.clear();
    opponentTeamController.clear();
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
