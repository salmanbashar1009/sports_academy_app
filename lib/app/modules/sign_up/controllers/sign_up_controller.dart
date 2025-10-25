import 'package:get/get.dart';

class SignUpController extends GetxController {
  //TODO: Implement SignUpController

  /// Role dropdown controller
  final RxString selectedRole = 'Select Role'.obs;
  final List<String> roles = ['Select Role','Admin/Coach', 'Player'];

  /// Team Name dropdown controller
  final RxString selectedTeam = 'Select Team'.obs;
  final List<String> teams = ['Select Team','Strive Ladies', 'Warriors Rugby'];

  /// Sport (Admin only) dropdown controller
  final RxString selectedSport = 'Select Sport'.obs;
  final List<String> sports = ['Select Sport','Hurling','Gaelic Football', 'Soccer', 'Rugby'];


}
