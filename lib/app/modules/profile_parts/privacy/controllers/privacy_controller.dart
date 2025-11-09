import 'package:get/get.dart';

class PrivacyController extends GetxController {
  // Observable for loading state
  final isLoading = false.obs;

  // List of privacy policy items
  final RxList<PrivacyItem> privacyItems = <PrivacyItem>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadPrivacyData();
  }

  // Load privacy policy data
  void loadPrivacyData() {
    isLoading.value = true;

    // Simulate API call or load from local data
    privacyItems.value = [
      PrivacyItem(
        number: '1.',
        text: 'Lorem ipsum dolor sit amet consectetur. Imperdiet iaculis convallis bibendum massa id elementum consectetur neque mauris.',
      ),
      PrivacyItem(
        number: '2.',
        text: 'Lorem ipsum dolor sit amet consectetur. Imperdiet iaculis convallis bibendum massa id elementum consectetur neque mauris.',
      ),
      PrivacyItem(
        number: '3.',
        text: 'Lorem ipsum dolor sit amet consectetur. Imperdiet iaculis convallis bibendum massa id elementum consectetur neque mauris.',
      ),
      PrivacyItem(
        number: '4.',
        text: 'Lorem ipsum dolor sit amet consectetur. Imperdiet iaculis convallis bibendum massa id elementum consectetur neque mauris.',
      ),
      PrivacyItem(
        number: '5.',
        text: 'Lorem ipsum dolor sit amet consectetur. Imperdiet iaculis convallis bibendum massa id elementum consectetur neque mauris.',
      ),
    ];

    isLoading.value = false;
  }

  @override
  void onClose() {
    super.onClose();
  }
}

// Model class for Privacy items
class PrivacyItem {
  final String number;
  final String text;

  PrivacyItem({
    required this.number,
    required this.text,
  });
}