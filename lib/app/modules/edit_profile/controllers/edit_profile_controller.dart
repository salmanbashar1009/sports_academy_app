import 'dart:convert';
import 'dart:io';
import 'package:bikelog_strive_app/app/modules/profile/controllers/profile_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../../../core/services/api_services/api_exception.dart';
import '../../../core/services/api_services/api_response/api_response.dart';
import '../../../core/services/api_services/api_service.dart';
import '../../../core/urls/urls.dart';
import '../../profile/models/user_response_by_id.dart';

class EditProfileController extends GetxController {
  final ProfileController userController = Get.find<ProfileController>();
  final ApiService apiService = ApiService();

  // ---------------- IMAGE ----------------
  Rx<File?> selectedProfileImage = Rx<File?>(null);

  Future<void> pickProfileImage({
    ImageSource source = ImageSource.gallery,
  }) async {
    try {
      final XFile? pickedFile = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1800,
        maxHeight: 1800,
        imageQuality: 85,
      );

      selectedProfileImage.value =
      pickedFile != null ? File(pickedFile.path) : null;
    } catch (e) {
      selectedProfileImage.value = null;
      Get.snackbar('Error', 'Could not select image');
    }
  }

  // ---------------- TEXT CONTROLLERS ----------------
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final locationController = TextEditingController();

  // ---------------- PHONE ----------------
  RxString initialPhoneNumber = ''.obs;
  RxString initialCountryDialCode = '+1'.obs;
  RxString initialCountryCode = 'US'.obs;

  final storage = const FlutterSecureStorage();
  final isLoading = false.obs;

  // ---------------- INIT ----------------
  @override
  void onInit() {
    super.onInit();


    /// Listen for user availability safely
    ever(userController.currentUser, _prefillUserData);

    // Prefill fields (replace with real user data in production)
    final user = userController.currentUser.value;

    firstNameController.text = user?.firstName ?? '';
    lastNameController.text = user?.lastName ?? '';
    emailController.text = user?.email ?? '';
    locationController.text = user?.location ?? '';

    initialPhoneNumber.value = user?.phone?['number'] ?? '';
    initialCountryDialCode.value = user?.phone?['code'] ?? '+1';
    initialCountryCode.value = user?.phone?['flag'] ?? 'US';

  }

  // ---------------- PREFILL ----------------
  void _prefillUserData(UserResponseByID? user) {
    if (user == null) return;

    firstNameController.text = user.firstName ?? '';
    lastNameController.text = user.lastName ?? '';
    emailController.text = user.email ?? '';
    locationController.text = user.location ?? '';

    initialPhoneNumber.value = user.phone?['number'] ?? '';
    initialCountryDialCode.value = user.phone?['code'] ?? '+1';
    initialCountryCode.value = user.phone?['flag'] ?? 'US';
  }

  // ---------------- EDIT PROFILE ----------------
  Future<void> updateProfile() async {
    if (isLoading.value) {
      Get.snackbar('Please wait', 'Request already in progress');
      return;
    }

    isLoading.value = true;

    try {
      final userId = await storage.read(key: 'userId');
      if (userId == null || userId.isEmpty) {
        Get.snackbar('Error', 'User not logged in');
        return;
      }

      // Prepare form fields according to API requirements
      final fields = <String, String>{
        'firstName': firstNameController.text.trim(),
        'lastName': lastNameController.text.trim(),
        'phone': initialPhoneNumber.value,
      };

      // Add location as JSON string if available
      if (locationController.text.isNotEmpty) {
        // For now, using dummy coordinates. In production, get real lat/lng
        fields['location'] = jsonEncode({
          'lat': 10.00,
          'lng': 10.00,
        });
      }

      // Add position and age if needed (optional fields)
      // fields['position'] = 'winger';
      // fields['age'] = '25';

      // Prepare file list for image upload
      List<http.MultipartFile>? files;
      if (selectedProfileImage.value != null) {
        files = [
          await http.MultipartFile.fromPath(
            'imageUrl', // API expects 'imageUrl' field name
            selectedProfileImage.value!.path,
            contentType: http.MediaType('image', 'jpeg'),
          ),
        ];
        debugPrint('Uploading profile image: ${selectedProfileImage.value!.path}');
      }

      debugPrint('Updating profile for user: $userId');
      debugPrint('Fields: $fields');

      // Call API with PATCH method
      final rawResponse = await apiService.multipart<Map<String, dynamic>>(
        path: Urls.editProfile(userId),
        fields: fields,
        files: files,
        method: 'PATCH', // API uses PATCH
      );

      debugPrint('=== EDIT PROFILE RESPONSE: ${jsonEncode(rawResponse)}');

      final apiResponse =
          ApiResponse<UserResponseByID>.fromJson(rawResponse, (json) {
        if (json is Map<String, dynamic>) {
          return UserResponseByID.fromJson(json);
        }
        throw const FormatException('Invalid user data format');
      });

      if (apiResponse.success && apiResponse.data != null) {
        // Update ProfileController with new data
        userController.currentUser.value = apiResponse.data;
        userController.userResponse.value = apiResponse;
        
        // Update storage with new data
        await storage.write(key: 'firstName', value: apiResponse.data!.firstName);
        await storage.write(key: 'lastName', value: apiResponse.data!.lastName ?? '');
        if (apiResponse.data!.imageUrl != null) {
          await storage.write(key: 'profileImageUrl', value: apiResponse.data!.imageUrl!);
        }
        
        // Update ProfileController storage observables
        userController.storageFirstName.value = apiResponse.data!.firstName;
        userController.storageLastName.value = apiResponse.data!.lastName ?? '';
        if (apiResponse.data!.imageUrl != null) {
          userController.storageImageUrl.value = apiResponse.data!.imageUrl!;
        }

        Get.snackbar(
          'Success',
          apiResponse.message ?? 'Profile updated successfully',
          snackPosition: SnackPosition.BOTTOM,
        );
        
        // Go back to profile screen
        Get.back();
      } else {
        Get.snackbar(
          'Error',
          apiResponse.message ?? 'Failed to update profile',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } on ApiException catch (e) {
      debugPrint('ApiException: ${e.message}');
      Get.snackbar('Error', e.message, snackPosition: SnackPosition.BOTTOM);
    } catch (e, stackTrace) {
      debugPrint('Unexpected error: $e');
      debugPrint('Stack trace: $stackTrace');
      Get.snackbar(
        'Error',
        'An unexpected error occurred',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // ---------------- DISPOSE ----------------
  @override
  void onClose() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    locationController.dispose();
    super.onClose();
  }
}


// class EditProfileController extends GetxController {
//   final userController = Get.find<ProfileController>();
//
//   // Inject ApiService (GetX dependency injection)
//   final ApiService apiService = ApiService();
//
//   // update profile image controller
//   Rx<File?> selectedProfileImage = Rx<File?>(null);
//
// // Add this method
//   Future<void> pickProfileImage({ImageSource source = ImageSource.gallery}) async {
//     try {
//       final XFile? pickedFile = await ImagePicker().pickImage(
//         source: source,
//         maxWidth: 1800,
//         maxHeight: 1800,
//         imageQuality: 85,
//       );
//
//       if (pickedFile != null) {
//         selectedProfileImage.value = File(pickedFile.path);
//         debugPrint('Profile image selected: ${pickedFile.path}');
//       } else {
//         selectedProfileImage.value = null;
//       }
//     } catch (e) {
//       debugPrint('Error picking image: $e');
//       selectedProfileImage.value = null;
//       Get.snackbar('Error', 'Could not select image');
//     }
//   }
//
//   // Text controllers
//   final TextEditingController firstNameController = TextEditingController();
//   final TextEditingController lastNameController = TextEditingController();
//   final TextEditingController emailController = TextEditingController();
//   final TextEditingController locationController = TextEditingController();
//
//   // Phone number observables
//   RxString initialPhoneNumber = ''.obs;
//   RxString initialCountryDialCode = '+1'.obs;
//   RxString initialCountryCode = 'US'.obs;
//
//   final storage = const FlutterSecureStorage();
//   final isLoading = false.obs;
//
//   @override
//   void onInit() {
//     super.onInit();
//
//     // Prefill fields (replace with real user data in production)
//     final user = userController.currentUser.value;
//     assert(user != null);
//
//     firstNameController.text = user!.firstName;
//     lastNameController.text = user.lastName!;
//     emailController.text = user.email;
//     locationController.text = user.location!;
//
//     initialPhoneNumber.value =user.phone!['number'];
//     initialCountryDialCode.value = user.phone!['code'];
//     initialCountryCode.value = user.phone!['flag'];
//   }
//
//   Future<ApiResponse<UserResponseByID>> editProfile(
//       {
//     required String firstName,
//     required String lastName,
//     required String phone,
//     required double lat,
//     required double lng,
//     required String position,
//     required int age,
//     String? imageUrl,
//     File? profileImageFile,
//   }
//   ) async {
//     if (isLoading.value) {
//       return ApiResponse<UserResponseByID>(
//         success: false,
//         message: 'Request already in progress',
//         data: null,
//       );
//     }
//
//     isLoading.value = true;
//
//     try {
//       final String? userId = await storage.read(key: 'userId');
//
//       if (userId == null || userId.isEmpty) {
//         return ApiResponse<UserResponseByID>(
//           success: false,
//           message: 'User not logged in',
//           data: null,
//         );
//       }
//
//       debugPrint('Editing profile for user ID: $userId');
//
//       // Prepare form fields
//       final Map<String, String> fields = {
//         'firstName': firstNameController.text,
//         'lastName': lastNameController.text,
//         'phone': initialPhoneNumber.value,
//         // 'position': position,
//         // 'age': age.toString(),
//         'location': locationController.text,
//       };
//
//       // Add imageUrl only if no file is being uploaded
//       if (imageUrl != null && imageUrl.isNotEmpty && profileImageFile == null) {
//         fields['imageUrl'] = imageUrl;
//       }
//
//       // Prepare file list
//       List<http.MultipartFile>? files;
//       if (profileImageFile != null) {
//         final multipartFile = await http.MultipartFile.fromPath(
//           'image', // Backend field name — change if your API expects something else
//           profileImageFile.path,
//           contentType: http.MediaType(
//             'image',
//             'jpeg',
//           ), // Adjust for png/webp if needed
//         );
//         files = [multipartFile];
//         debugPrint('Attached profile image: ${profileImageFile.path}');
//       }
//
//       // Call ApiService multipart method
//       final dynamic rawResponse = await apiService
//           .multipart<Map<String, dynamic>>(
//             path: Urls.editProfile(userId),
//             fields: fields,
//             files: files,
//             method: 'PUT', // or 'PATCH' if your backend uses PATCH
//           );
//
//       debugPrint('=== EDIT PROFILE RAW RESPONSE: ${jsonEncode(rawResponse)}');
//
//       if (rawResponse == null) {
//         return ApiResponse<UserResponseByID>(
//           success: false,
//           message: 'No response from server',
//           data: null,
//         );
//       }
//
//       if (rawResponse is! Map<String, dynamic>) {
//         return ApiResponse<UserResponseByID>(
//           success: false,
//           message: 'Invalid response format',
//           data: null,
//         );
//       }
//
//       // Deserialize response data
//       final apiResponse = ApiResponse<UserResponseByID>.fromJson(rawResponse, (
//         json,
//       ) {
//         // if (json == null) return null;
//         if (json is Map<String, dynamic>) {
//           return UserResponseByID.fromJson(json);
//         }
//         throw FormatException('Invalid data format');
//       });
//
//       debugPrint('EDIT PROFILE Success: ${apiResponse.success}');
//       debugPrint('Message: ${apiResponse.message}');
//
//       // Update shared user state
//       userController.userResponse.value = apiResponse;
//       if (apiResponse.success && apiResponse.data != null) {
//         userController.currentUser.value = apiResponse.data;
//         debugPrint(
//           'currentUser updated: ${userController.currentUser.value?.firstName} ${userController.currentUser.value?.lastName}',
//         );
//       }
//
//       return apiResponse;
//     } on ApiException catch (e) {
//       debugPrint('ApiException: ${e.message}');
//       final errorResponse = ApiResponse<UserResponseByID>(
//         success: false,
//         message: e.message,
//         data: null,
//       );
//       userController.userResponse.value = errorResponse;
//       return errorResponse;
//     } catch (e, stackTrace) {
//       debugPrint('Unexpected error in editProfile: $e');
//       debugPrint('Stack trace: $stackTrace');
//       final errorResponse = ApiResponse<UserResponseByID>(
//         success: false,
//         message: 'An unexpected error occurred',
//         data: null,
//       );
//       userController.userResponse.value = errorResponse;
//       return errorResponse;
//     } finally {
//       isLoading.value = false;
//     }
//   }
//
//   @override
//   void onClose() {
//     firstNameController.dispose();
//     emailController.dispose();
//     locationController.dispose();
//     super.onClose();
//   }
// }


///   Don't remove this : will use later if needed

// class ApiService {
//   // ...existing code...
//
//   Future<dynamic> multipart<T>({
//     required String path,
//     required Map<String, String> fields,
//     List<http.MultipartFile>? files,
//     String method = 'POST',
//   }) async {
//     final uri = Uri.parse(path);
//     final request = http.MultipartRequest(method, uri);
//
//     request.fields.addAll(fields);
//     if (files != null) {
//       request.files.addAll(files);
//     }
//
//     // Add headers if needed
//     // request.headers['Authorization'] = 'Bearer YOUR_TOKEN';
//
//     final streamedResponse = await request.send();
//     final response = await http.Response.fromStream(streamedResponse);
//
//     if (response.statusCode >= 200 && response.statusCode < 300) {
//       return jsonDecode(response.body);
//     } else {
//       throw Exception('Failed with status: ${response.statusCode}');
//     }
//   }
//
//  // existing code............
// }
