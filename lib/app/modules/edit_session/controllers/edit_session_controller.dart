import 'package:bikelog_strive_app/app/modules/session_form/controllers/session_form_controller.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart' hide FormData, MultipartFile;
import 'dart:convert';
import '../../../core/services/api_services/api_service.dart';

class EditSessionController extends SessionFormController {
  // Observable for cancel session checkbox
  var cancelSession = false.obs;
  
  // Store session data
  String? sessionId;
  String? sessionType;
  var isLoadingData = true.obs;
  
  @override
  final storage = const FlutterSecureStorage();
  final ApiService _api = ApiService();
  
  @override
  void onInit() {
    super.onInit();
    
    // Get session data from arguments
    if (Get.arguments != null) {
      sessionId = Get.arguments['sessionId'];
      sessionType = Get.arguments['sessionType'];
      
      debugPrint('📝 Editing session: $sessionId (Type: $sessionType)');
      
      // Set session type and disable it
      if (sessionType != null) {
        // Normalize session type to match dropdown format
        selectedSessionType.value = _normalizeSessionType(sessionType!);
      }
      
      // Load session data
      if (sessionId != null && sessionType != null) {
        loadSessionData(sessionId!, sessionType!);
      }
    }
  }
  
  /// Normalize session type from API to dropdown format
  String _normalizeSessionType(String type) {
    // Convert to lowercase and capitalize first letter
    final normalized = type.toLowerCase();
    switch (normalized) {
      case 'training':
        return 'Training';
      case 'match':
        return 'Match';
      case 'recovery':
        return 'Recovery';
      case 'gym':
        return 'GYM';
      default:
        return type; // Return as is if unknown
    }
  }
  
  /// Load session data from API based on type
  Future<void> loadSessionData(String id, String type) async {
    try {
      isLoadingData.value = true;
      
      Map<String, dynamic>? data;
      
      if (type == 'Match') {
        data = await _loadMatchSession(id);
      } else if (type == 'GYM') {
        data = await _loadGymSession(id);
      } else if (type == 'Recovery') {
        data = await _loadRecoverySession(id);
      } else if (type == 'Training') {
        data = await _loadTrainingSession(id);
      }
      
      if (data != null) {
        _populateForm(data, type);
      }
    } catch (e) {
      debugPrint('❌ Error loading session data: $e');
      Get.snackbar('Error', 'Failed to load session data');
    } finally {
      isLoadingData.value = false;
    }
  }
  
  /// Load Match Session
  Future<Map<String, dynamic>?> _loadMatchSession(String id) async {
    final response = await _api.get<Map<String, dynamic>>(
      path: '/matchSession/$id',
    );
    return response?['data'];
  }
  
  /// Load GYM Session
  Future<Map<String, dynamic>?> _loadGymSession(String id) async {
    final teamId = await storage.read(key: 'teamId');
    final response = await _api.get<Map<String, dynamic>>(
      path: '/gymSession/byTeamId/$teamId',
    );
    
    if (response != null && response['data'] is List) {
      final sessions = response['data'] as List;
      return sessions.firstWhere(
        (s) => s['_id'] == id,
        orElse: () => null,
      );
    }
    return response?['data'];
  }
  
  /// Load Recovery Session
  Future<Map<String, dynamic>?> _loadRecoverySession(String id) async {
    final response = await _api.get<Map<String, dynamic>>(
      path: '/recoverySession/$id',
    );
    return response?['data'];
  }
  
  /// Load Training Session
  Future<Map<String, dynamic>?> _loadTrainingSession(String id) async {
    final teamId = await storage.read(key: 'teamId');
    final response = await _api.get<Map<String, dynamic>>(
      path: '/trainingSession/team/$teamId',
    );
    
    if (response != null && response['data'] is List) {
      final sessions = response['data'] as List;
      return sessions.firstWhere(
        (s) => s['_id'] == id,
        orElse: () => null,
      );
    }
    return response?['data'];
  }
  
  /// Populate form with loaded data
  void _populateForm(Map<String, dynamic> data, String type) {
    // Common fields
    if (data['dateTime'] != null) {
      form.value.dateTime = DateTime.parse(data['dateTime']);
      update();
    }
    
    locationController.text = data['locationName'] ?? '';
    notesController.text = data['note'] ?? '';
    
    // Type-specific fields
    if (type == 'Match') {
      opponentTeamController.text = data['opponentTeamName'] ?? '';
      if (data['competition'] != null) {
        // Convert API value to dropdown display value
        selectedCompetition.value = _apiToDropdownCompetition(data['competition']);
      }
    } else if (type == 'GYM') {
      if (data['exercises'] != null && data['exercises'] is List) {
        selectedExercises.assignAll(
          List<String>.from(data['exercises'])
        );
      }
    } else if (type == 'Recovery' || type == 'Training') {
      if (data['intensity'] != null) {
        selectedIntensity.value = data['intensity'];
      }
    }
  }
  
  /// Convert API competition format to dropdown display format
  String _apiToDropdownCompetition(String apiValue) {
    switch (apiValue.toLowerCase()) {
      case 'challengegame':
        return 'Challenge game';
      case 'league':
        return 'League';
      case 'championship':
        return 'Championship';
      case 'cup':
        return 'Cup';
      default:
        return 'League'; // Default fallback
    }
  }
  
  /// Convert dropdown display format to API format
  String _dropdownToApiCompetition(String dropdownValue) {
    switch (dropdownValue) {
      case 'Challenge game':
        return 'challengeGame';
      case 'League':
        return 'league';
      case 'Championship':
        return 'championship';
      case 'Cup':
        return 'cup';
      default:
        return 'league';
    }
  }
  
  /// Save changes (update or cancel session)
  Future<void> saveChanges() async {
    if (sessionId == null || sessionType == null) {
      Get.snackbar('Error', 'Session data missing');
      return;
    }
    
    if (cancelSession.value) {
      await cancelThisSession();
      return;
    }
    
    // Validate
    if (form.value.dateTime == null) {
      Get.snackbar('Error', 'Please select a date and time');
      return;
    }
    
    isLoading.value = true;
    
    try {
      bool success = false;
      
      if (sessionType == 'Match') {
        success = await updateMatchSession();
      } else if (sessionType == 'GYM') {
        success = await updateGymSession();
      } else if (sessionType == 'Recovery') {
        success = await updateRecoverySession();
      } else if (sessionType == 'Training') {
        success = await updateTrainingSession();
      }
      
      if (success) {
        Get.snackbar(
          'Success',
          'Session updated successfully',
          backgroundColor: Colors.green,
        );
        Get.back();
      }
    } catch (e) {
      debugPrint('❌ Error updating session: $e');
      Get.snackbar('Error', 'Failed to update session');
    } finally {
      isLoading.value = false;
    }
  }
  
  /// Update Match Session
  Future<bool> updateMatchSession() async {
    final token = await storage.read(key: 'accessToken');
    
    final formData = FormData();
    // Convert dropdown value to API format
    formData.fields.add(MapEntry('competition', _dropdownToApiCompetition(selectedCompetition.value)));
    formData.fields.add(MapEntry('dateTime', form.value.dateTime!.toIso8601String()));
    formData.fields.add(MapEntry('locationName', locationController.text.trim()));
    formData.fields.add(MapEntry('note', notesController.text.trim()));
    formData.fields.add(MapEntry('opponentTeamName', opponentTeamController.text.trim()));
    
    // TODO: Implement media upload
    // if (_pickedFilePath != null) {
    //   formData.files.add(
    //     MapEntry('media', await MultipartFile.fromFile(_pickedFilePath!)),
    //   );
    // }
    
    final response = await _api.createTrainingSession(
      path: '/matchSession/$sessionId',
      formData: formData,
      token: token!,
      rawToken: true,
      method: 'PATCH',
    );
    
    return response?['success'] == true;
  }
  
  /// Update GYM Session
  Future<bool> updateGymSession() async {
    final token = await storage.read(key: 'accessToken');
    
    final formData = FormData();
    formData.fields.add(MapEntry('dateTime', form.value.dateTime!.toIso8601String()));
    formData.fields.add(MapEntry('location', jsonEncode({'lat': 20, 'lng': 11})));
    formData.fields.add(MapEntry('locationName', locationController.text.trim()));
    formData.fields.add(MapEntry('exercises', jsonEncode(selectedExercises)));
    formData.fields.add(MapEntry('note', notesController.text.trim()));
    
    // TODO: Implement media upload
    // if (_pickedFilePath != null) {
    //   formData.files.add(
    //     MapEntry('media', await MultipartFile.fromFile(_pickedFilePath!)),
    //   );
    // }
    
    final response = await _api.createTrainingSession(
      path: '/gymSession/$sessionId',
      formData: formData,
      token: token!,
      rawToken: true,
      method: 'PATCH',
    );
    
    return response?['success'] == true;
  }
  
  /// Update Recovery Session
  Future<bool> updateRecoverySession() async {
    final token = await storage.read(key: 'accessToken');
    final teamId = await storage.read(key: 'teamId');
    final coachId = await storage.read(key: 'userId');
    
    final formData = FormData();
    formData.fields.add(MapEntry('teamId', teamId!));
    formData.fields.add(MapEntry('coachId', coachId!));
    formData.fields.add(MapEntry('dateTime', form.value.dateTime!.toIso8601String()));
    formData.fields.add(MapEntry('location', jsonEncode({'lat': 20, 'lng': 33})));
    formData.fields.add(MapEntry('locationName', locationController.text.trim()));
    formData.fields.add(MapEntry('note', notesController.text.trim()));
    formData.fields.add(MapEntry('intensity', selectedIntensity.value));
    
    // TODO: Implement media upload
    // if (_pickedFilePath != null) {
    //   formData.files.add(
    //     MapEntry('media', await MultipartFile.fromFile(_pickedFilePath!)),
    //   );
    // }
    
    final response = await _api.createTrainingSession(
      path: '/recoverySession/$sessionId',
      formData: formData,
      token: token!,
      rawToken: true,
      method: 'PATCH',
    );
    
    return response?['success'] == true;
  }
  
  /// Update Training Session
  Future<bool> updateTrainingSession() async {
    final token = await storage.read(key: 'accessToken');
    
    final formData = FormData();
    formData.fields.add(MapEntry('intensity', selectedIntensity.value));
    formData.fields.add(MapEntry('dateTime', form.value.dateTime!.toIso8601String()));
    formData.fields.add(MapEntry('locationName', locationController.text.trim()));
    formData.fields.add(MapEntry('note', notesController.text.trim()));
    
    // TODO: Implement media upload
    // if (_pickedFilePath != null) {
    //   formData.files.add(
    //     MapEntry('media', await MultipartFile.fromFile(_pickedFilePath!)),
    //   );
    // }
    
    final response = await _api.createTrainingSession(
      path: '/trainingSession/$sessionId',
      formData: formData,
      token: token!,
      rawToken: true,
      method: 'PATCH',
    );
    
    return response?['success'] == true;
  }
  
  /// Cancel session
  Future<void> cancelThisSession() async {
    // TODO: Implement cancel session API
    debugPrint('🚫 Canceling session: $sessionId');
    Get.snackbar('Success', 'Session canceled');
    Get.back();
  }
  
  /// Cancel editing
  void cancelEditing() {
    Get.back();
  }
}
