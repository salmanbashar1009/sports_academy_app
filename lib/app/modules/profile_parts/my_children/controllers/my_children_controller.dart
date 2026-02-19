import 'package:bikelog_strive_app/app/core/services/api_services/api_service.dart';
import 'package:bikelog_strive_app/app/data/models/child_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class MyChildrenController extends GetxController {
  final selectedTab = 'linked'.obs; // 'linked' or 'add'
  final children = <ChildData>[].obs;
  final isLoading = false.obs;

  // Add Child Dialog Controllers
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final dobController = TextEditingController();
  final positionController = TextEditingController();
  final inviteCodeController = TextEditingController();
  final notesController = TextEditingController();

  final selectedDob = Rxn<DateTime>();

  @override
  void onInit() {
    super.onInit();
    fetchChildren();
  }

  @override
  void onClose() {
    firstNameController.dispose();
    lastNameController.dispose();
    dobController.dispose();
    positionController.dispose();
    inviteCodeController.dispose();
    notesController.dispose();
    super.onClose();
  }

  void clearDialogFields() {
    firstNameController.clear();
    lastNameController.clear();
    dobController.clear();
    positionController.clear();
    inviteCodeController.clear();
    notesController.clear();
    selectedDob.value = null;
  }

  void prepopulateFields(ChildData child) {
    firstNameController.text = child.name?.split(' ').first ?? '';
    lastNameController.text = child.name?.contains(' ') == true
        ? child.name!.split(' ').skip(1).join(' ')
        : '';
    selectedDob.value = child.joinedAt;
    if (selectedDob.value != null) {
      dobController.text = DateFormat('dd/MM/yyyy').format(selectedDob.value!);
    }
    positionController.text = child.position ?? '';
    notesController.text = child.notes ?? '';
  }

  Future<void> fetchChildren() async {
    try {
      isLoading.value = true;
      final response = await ApiService().getChildren();
      if (response != null && response['success'] == true) {
        final childModel = ChildModel.fromJson(response);
        children.assignAll(childModel.data ?? []);
      }
    } catch (e) {
      print('Error fetching children: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void switchTab(String tab) {
    selectedTab.value = tab;
  }

  Future<void> addChild() async {
    if (firstNameController.text.isEmpty ||
        lastNameController.text.isEmpty ||
        selectedDob.value == null) {
      Get.snackbar(
        'Error',
        'Please fill in all required fields (First Name, Last Name, Date of Birth)',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
      return;
    }

    try {
      isLoading.value = true;
      final body = {
        "firstName": firstNameController.text,
        "lastName": lastNameController.text,
        "dateOfBirth": DateFormat('yyyy-MM-dd').format(selectedDob.value!),
        "inviteCode": inviteCodeController.text,
        "preferredPosition": positionController.text,
        "notes": notesController.text,
      };

      final response = await ApiService().createChild(body);
      if (response != null && response['success'] == true) {
        Get.back(); // Close dialog
        Get.snackbar(
          'Success',
          response['message'] ?? 'Child created successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.withOpacity(0.1),
          colorText: Colors.green,
        );
        fetchChildren(); // Refresh list
      } else {
        Get.snackbar(
          'Error',
          response?['message'] ?? 'Failed to create child',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.1),
          colorText: Colors.red,
        );
      }
    } catch (e) {
      print('Error adding child: $e');
      Get.snackbar(
        'Error',
        'An unexpected error occurred',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateChild(String childId) async {
    if (firstNameController.text.isEmpty ||
        lastNameController.text.isEmpty ||
        selectedDob.value == null) {
      Get.snackbar(
        'Error',
        'Please fill in all required fields (First Name, Last Name, Date of Birth)',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
      return;
    }

    try {
      isLoading.value = true;
      final body = {
        "firstName": firstNameController.text,
        "lastName": lastNameController.text,
        "dateOfBirth": DateFormat('yyyy-MM-dd').format(selectedDob.value!),
        "position": positionController.text,
        "notes": notesController.text,
      };

      final response = await ApiService().updateChild(childId, body);
      if (response != null && response['success'] == true) {
        Get.back(); // Close dialog
        Get.snackbar(
          'Success',
          response['message'] ?? 'Child updated successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.withOpacity(0.1),
          colorText: Colors.green,
        );
        fetchChildren(); // Refresh list
      } else {
        Get.snackbar(
          'Error',
          response?['message'] ?? 'Failed to update child',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.1),
          colorText: Colors.red,
        );
      }
    } catch (e) {
      print('Error updating child: $e');
      Get.snackbar(
        'Error',
        'An unexpected error occurred',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteChild(String childId) async {
    try {
      isLoading.value = true;
      final response = await ApiService().deleteChild(childId);
      if (response != null && response['success'] == true) {
        Get.snackbar(
          'Success',
          response['message'] ?? 'Child deleted successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.withOpacity(0.1),
          colorText: Colors.green,
        );
        fetchChildren(); // Refresh list
      } else {
        Get.snackbar(
          'Error',
          response?['message'] ?? 'Failed to delete child',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.1),
          colorText: Colors.red,
        );
      }
    } catch (e) {
      print('Error deleting child: $e');
      Get.snackbar(
        'Error',
        'An unexpected error occurred',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
