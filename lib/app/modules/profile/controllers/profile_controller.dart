import 'package:bikelog_strive_app/app/core/services/api_services/api_exception.dart';
import 'package:bikelog_strive_app/app/core/services/api_services/api_service.dart';
import 'package:bikelog_strive_app/app/modules/profile/models/user_response_by_id.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

import '../../../core/services/api_services/api_response/api_response.dart';
import '../../../core/urls/urls.dart';
import '../../../routes/app_pages.dart';

class ProfileController extends GetxController {
  //Implement ProfileController


  /// Handles value changes from dropdown and performs navigation if needed

  var selectedSport = 'Hurling'.obs;
  final List<String> sports = ['Hurling', 'Rugby', 'Football'];

  void navigateToSportsPage(String value) {
    switch (value) {
      case 'Hurling':
        Get.toNamed(Routes.MATCH);
      case 'Rugby':
        Get.toNamed(Routes.MATCH);
      case "Football":
        Get.toNamed(Routes.MATCH);
      default:
        Get.toNamed(Routes.MATCH);
    }
  }

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    getUserById();
  }

  /// get user controller
  final ApiService apiService = ApiService();

  // Observable for the API response
  final Rx<ApiResponse<UserResponseByID>?> userResponse = Rx<ApiResponse<UserResponseByID>?>(null);

  final isLoading = false.obs;
  final errorMsg = ''.obs;
  final storage = FlutterSecureStorage();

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
      // Read userId from storage
      final String? userId = await storage.read(key: 'userId');
      final String? accessToken = await storage.read(key: 'accessToken');

      if (userId == null || userId.isEmpty) {
        return ApiResponse<UserResponseByID>(
          success: false,
          message: 'User not logged in',
          data: null,
        );
      }

      debugPrint('user Id : $userId');

      // Make API call
      final dynamic rawResponse = await apiService.get(path:  Urls.getUserById(userId),token: accessToken,);

      // Check if response is null
      if (rawResponse == null) {
        return ApiResponse<UserResponseByID>(
          success: false,
          message: 'No response from server',
          data: null,
        );
      }

      // Ensure response is a Map<String, dynamic>
      if (rawResponse is! Map<String, dynamic>) {
        return ApiResponse<UserResponseByID>(
          success: false,
          message: 'Invalid response format: expected JSON object',
          data: null,
        );
      }

      // Deserialize using the generic ApiResponse
      final apiResponse = ApiResponse<UserResponseByID>.fromJson(
        rawResponse,
            (json) {
          if (json is Map<String, dynamic>) {
            return UserResponseByID.fromJson(json);
          }
          throw FormatException('Invalid data format in response');
        },
      );

      debugPrint('\n ==========>> Received user data: ${apiResponse.data}');

      userResponse.value = apiResponse;
      userResponse.refresh(); // ← THIS IS THE KEY FIX
      debugPrint('UserResponse observable refreshed');

      return apiResponse;
    } on ApiException catch (e) {
      // Handle known API errors (e.g., 401, 500 with message)
      return ApiResponse<UserResponseByID>(
        success: false,
        message: e.message ?? 'API request failed',
        data: null,
      );
    } catch (e) {
      // Handle unexpected errors (network, parsing, etc.)
      return ApiResponse<UserResponseByID>(
        success: false,
        message: 'An error occurred: $e',
        data: null,
      );
    } finally {
      // Always reset loading state
      isLoading.value = false;
    }
  }

}