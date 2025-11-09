import 'package:get/get.dart';

class AboutUsController extends GetxController {
  // Observable for loading state
  final isLoading = false.obs;

  // List of about us items
  final RxList<AboutUsItem> aboutItems = <AboutUsItem>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadAboutUsData();
  }

  // Load about us data
  void loadAboutUsData() {
    isLoading.value = true;

    // Simulate API call or load from local data
    aboutItems.value = [
      AboutUsItem(
        number: '1.',
        text: 'Lorem ipsum dolor sit amet consectetur. Imperdiet iaculis convallis bibendum massa id elementum consectetur neque mauris.',
      ),
      AboutUsItem(
        number: '2.',
        text: 'Lorem ipsum dolor sit amet consectetur. Imperdiet iaculis convallis bibendum massa id elementum consectetur neque mauris.',
      ),
      AboutUsItem(
        number: '3.',
        text: 'Lorem ipsum dolor sit255 amet consectetur. Imperdiet iaculis convallis bibendum massa id elementum consectetur neque mauris.',
      ),
      AboutUsItem(
        number: '4.',
        text: 'Lorem ipsum dolor sit amet consectetur. Imperdiet iaculis convallis bibendum massa id elementum consectetur neque mauris.',
      ),
      AboutUsItem(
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

// Model class for About Us items
class AboutUsItem {
  final String number;
  final String text;

  AboutUsItem({
    required this.number,
    required this.text,
  });
}