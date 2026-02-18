import 'package:get/get.dart';

class MyChildrenController extends GetxController {
  final selectedTab = 'linked'.obs; // 'linked' or 'add'
  final children = <Map<String, dynamic>>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchChildren();
  }

  Future<void> fetchChildren() async {
    try {
      isLoading.value = true;
      // TODO: Fetch children from API
      // For now, empty list
      children.clear();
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
    try {
      isLoading.value = true;
      // TODO: Implement add child logic
    } catch (e) {
      print('Error adding child: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
