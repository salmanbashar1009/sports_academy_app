import 'package:get/get.dart';

class TermsOfServiceController extends GetxController {
  // Observable for loading state
  final isLoading = false.obs;

  // List of terms of service items
  final RxList<TermsItem> termsItems = <TermsItem>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadTermsData();
  }

  // Load terms of service data
  void loadTermsData() {
    isLoading.value = true;

    // Simulate API call or load from local data
    termsItems.value = [
      TermsItem(
        number: '1.',
        text: 'Lorem ipsum dolor sit amet consectetur. Imperdiet iaculis convallis bibendum massa id elementum consectetur neque mauris.',
      ),
      TermsItem(
        number: '2.',
        text: 'Lorem ipsum dolor sit amet consectetur. Imperdiet iaculis convallis bibendum massa id elementum consectetur neque mauris.',
      ),
      TermsItem(
        number: '3.',
        text: 'Lorem ipsum dolor sit amet consectetur. Imperdiet iaculis convallis bibendum massa id elementum consectetur neque mauris.',
      ),
      TermsItem(
        number: '4.',
        text: 'Lorem ipsum dolor sit amet consectetur. Imperdiet iaculis convallis bibendum massa id elementum consectetur neque mauris.',
      ),
      TermsItem(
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

// Model class for Terms items
class TermsItem {
  final String number;
  final String text;

  TermsItem({
    required this.number,
    required this.text,
  });
}