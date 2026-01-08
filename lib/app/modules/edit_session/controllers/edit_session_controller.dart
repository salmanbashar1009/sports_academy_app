import 'package:bikelog_strive_app/app/modules/session_form/controllers/session_form_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EditSessionController extends SessionFormController {
  // Observable for cancel session checkbox
  var cancelSession = false.obs;
  
  // Store session ID
  String? sessionId;
  
  @override
  void onInit() {
    super.onInit();
    
    // Get session ID from arguments
    if (Get.arguments != null && Get.arguments['sessionId'] != null) {
      sessionId = Get.arguments['sessionId'];
      debugPrint('📝 Editing session: $sessionId');
      
      // TODO: Load session data from API
      // loadSessionData(sessionId!);
    }
  }
  
  /// Save changes to the session
  Future<void> saveChanges() async {
    try {
      if (cancelSession.value) {
        // Handle session cancellation
        debugPrint('🚫 Cancelling session: $sessionId');
        
        // TODO: Call API to cancel session
        // await cancelSessionAPI(sessionId!);
        
        Get.snackbar(
          'Session Cancelled',
          'The session has been cancelled successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange.shade100,
          duration: const Duration(seconds: 2),
        );
        
        Get.back();
      } else {
        // Handle session update
        debugPrint('💾 Saving changes to session: $sessionId');
        
        // Validate required fields
        if (form.value.dateTime == null) {
          Get.snackbar(
            'Validation Error',
            'Please select a Date & Time',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.shade100,
          );
          return;
        }
        
        // TODO: Call appropriate API based on session type
        // if (selectedSessionType.value == 'Match') {
        //   await updateMatchSession();
        // } else if (selectedSessionType.value == 'GYM') {
        //   await updateGymSession();
        // } else {
        //   await updateTrainingSession();
        // }
        
        Get.snackbar(
          'Success',
          'Session updated successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade100,
          duration: const Duration(seconds: 2),
        );
        
        Get.back();
      }
    } catch (e) {
      debugPrint('❌ Error saving session: $e');
      Get.snackbar(
        'Error',
        'Failed to save changes. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
      );
    }
  }
  
  // TODO: Implement loadSessionData to fetch session details from API
  // Future<void> loadSessionData(String id) async {
  //   // Fetch session data and populate form fields
  // }
}
