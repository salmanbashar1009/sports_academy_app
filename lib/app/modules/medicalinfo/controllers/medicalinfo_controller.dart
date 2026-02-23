import 'package:get/get.dart';

class MedicalinfoController extends GetxController {
  // Lists for allergies and medical conditions
  final allergies = <String>[].obs;
  final conditions = <String>[].obs;

  final isSaving = false.obs;

  void addAllergy(String text) {
    final value = text.trim();
    if (value.isEmpty) return;
    allergies.add(value);
  }

  void addCondition(String text) {
    final value = text.trim();
    if (value.isEmpty) return;
    conditions.add(value);
  }

  void removeAllergyAt(int index) {
    if (index >= 0 && index < allergies.length) allergies.removeAt(index);
  }

  void removeConditionAt(int index) {
    if (index >= 0 && index < conditions.length) conditions.removeAt(index);
  }

  Future<bool> saveMedicalInfo() async {
    try {
      isSaving.value = true;
      // TODO: wire to API to save medical info for player
      await Future.delayed(const Duration(milliseconds: 400));
      return true;
    } catch (_) {
      return false;
    } finally {
      isSaving.value = false;
    }
  }
}
