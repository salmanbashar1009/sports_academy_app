import 'dart:convert';

import 'package:bikelog_strive_app/app/core/services/api_services/api_exception.dart';
import 'package:bikelog_strive_app/app/core/services/api_services/api_service.dart';
import 'package:bikelog_strive_app/app/modules/profile/models/user_response_by_id.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import '../../../core/services/api_services/api_response/api_response.dart';
import '../../../core/urls/urls.dart';
// import '../../../routes/app_pages.dart'; // Removed to avoid circular dependency

class ProfileController extends GetxController {
  //Implement ProfileController

  /// Handles value changes from dropdown and performs navigation if needed

  var selectedSport = 'Hurling'.obs;
  final List<String> sports = ['Hurling', 'Rugby', 'Football'];

  void navigateToSportsPage(String value) {
    switch (value) {
      case 'Hurling':
        Get.toNamed('/match');
      case 'Rugby':
        Get.toNamed('/match');
      case "Football":
        Get.toNamed('/match');
      default:
        Get.toNamed('/match');
    }
  }

  @override
  void onInit() {
    //implement onInit
    super.onInit();
    _loadUserDataFromStorage();
    getUserById();
  }

  /// Load user data from storage (saved during login)
  Future<void> _loadUserDataFromStorage() async {
    try {
      final firstName = await storage.read(key: 'firstName');
      final lastName = await storage.read(key: 'lastName');
      final profileImageUrl = await storage.read(key: 'profileImageUrl');
      final email = await storage.read(key: 'email');
      final role = await storage.read(key: 'role');
      final teamName = await storage.read(key: 'teamName');
      final sport = await storage.read(key: 'sport');

      debugPrint('📱 Loading from storage:');
      debugPrint('   firstName: $firstName');
      debugPrint('   lastName: $lastName');
      debugPrint('   profileImageUrl: $profileImageUrl');
      debugPrint('   email: $email');
      debugPrint('   role: $role');
      debugPrint('   teamName: $teamName');
      debugPrint('   sport: $sport');

      // Update observable variables for immediate UI display
      if (firstName != null) storageFirstName.value = firstName;
      if (lastName != null) storageLastName.value = lastName;
      if (profileImageUrl != null) storageImageUrl.value = profileImageUrl;
      if (email != null) storageEmail.value = email;
      if (role != null) storageRole.value = role;
      if (teamName != null) storageTeamName.value = teamName;
      if (sport != null) storageSport.value = sport;

      debugPrint('✅ Loaded user data from storage and updated observables');
    } catch (e) {
      debugPrint('❌ Error loading from storage: $e');
    }
  }

  /// get user controller
  final ApiService apiService = ApiService();

  // Full API response (useful for success/message handling)
  final userResponse = Rx<ApiResponse<UserResponseByID>?>(null);

  // Separated observable just for the user data (easier UI binding)
  final currentUser = Rx<UserResponseByID?>(null);

  final isLoading = false.obs;
  final errorMsg = ''.obs;
  final storage = FlutterSecureStorage();

  // Observable variables for immediate display from storage
  final storageFirstName = ''.obs;
  final storageLastName = ''.obs;
  final storageImageUrl = ''.obs;
  final storageEmail = ''.obs;
  final storageRole = ''.obs;
  final storageTeamName = ''.obs;
  final storageSport = ''.obs;

  // get user by id
  Future<ApiResponse<UserResponseByID>?> getUserById() async {
    if (isLoading.value) {
      return ApiResponse<UserResponseByID>(
        success: false,
        message: 'Request already in progress',
        data: null,
      );
    }

    isLoading.value = true;

    try {
      // Read userId and token from storage
      final String? userId = await storage.read(key: 'userId');
      final String? accessToken = await storage.read(key: 'accessToken');

      if (userId == null || userId.isEmpty) {
        return ApiResponse<UserResponseByID>(
          success: false,
          message: 'User not logged in',
          data: null,
        );
      }

      debugPrint('Fetching user with ID: $userId');

      // Make API call
      final dynamic rawResponse = await apiService.get(
        path: Urls.getUserById(userId),
        token: accessToken,
      );

      // === DEBUG: Check raw response ===
      debugPrint('=== RAW RESPONSE TYPE: ${rawResponse.runtimeType}');
      debugPrint(
        '=== RAW RESPONSE BODY: ${jsonEncode(rawResponse)}',
      ); // Safe pretty print

      if (rawResponse == null) {
        debugPrint('ERROR: rawResponse is null');
        return ApiResponse<UserResponseByID>(
          success: false,
          message: 'No response from server',
          data: null,
        );
      }

      if (rawResponse is! Map<String, dynamic>) {
        debugPrint(
          'ERROR: Expected Map<String, dynamic>, got ${rawResponse.runtimeType}',
        );
        return ApiResponse<UserResponseByID>(
          success: false,
          message: 'Invalid response format: not a JSON object',
          data: null,
        );
      }

      debugPrint('Raw response is valid Map - proceeding to deserialize...');

      // Deserialize the generic ApiResponse
      final apiResponse = ApiResponse<UserResponseByID>.fromJson(rawResponse, (
        json,
      ) {
        debugPrint('Inner "data" field type: ${json.runtimeType}');
        debugPrint('Inner "data" value: ${jsonEncode(json)}');

        if (json is Map<String, dynamic>) {
          return UserResponseByID.fromJson(json);
        }

        throw FormatException(
          'Expected data to be a Map or null, got ${json.runtimeType}',
        );
      });

      // === SUCCESS: Data parsed correctly ===
      debugPrint('==========>> API Response Success: ${apiResponse.success}');
      debugPrint('==========>> Message: ${apiResponse.message}');
      debugPrint('==========>> Received user data: ${apiResponse.data}');

      // Update observables - THIS TRIGGERS UI UPDATE
      userResponse.value = apiResponse;

      // Also update direct user observable (highly recommended for clean UI)
      if (apiResponse.success && apiResponse.data != null) {
        currentUser.value = apiResponse.data;
        debugPrint('currentUser updated with: ${currentUser.value?.firstName}');
      } else {
        currentUser.value = null;
      }

      return apiResponse;
    } on ApiException catch (e) {
      debugPrint('ApiException: ${e.message}');
      final errorResponse = ApiResponse<UserResponseByID>(
        success: false,
        message: e.message,
        data: null,
      );
      userResponse.value = errorResponse;
      currentUser.value = null;
      return errorResponse;
    } catch (e, stackTrace) {
      debugPrint('Unexpected error: $e');
      debugPrint('Stack trace: $stackTrace');

      final errorResponse = ApiResponse<UserResponseByID>(
        success: false,
        message: 'An unexpected error occurred: $e',
        data: null,
      );
      userResponse.value = errorResponse;
      currentUser.value = null;
      return errorResponse;
    } finally {
      isLoading.value = false;
    }
  }

  /// Refresh both storage and API data
  Future<void> refreshProfile() async {
    await _loadUserDataFromStorage();
    await getUserById();
  }
}
