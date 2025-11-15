import 'package:get/get.dart';

class ProfileViewTeamController extends GetxController {
  // Observable variables
  final trainingAttendance = '92%'.obs;
  final matchAttendance = '88%'.obs;
  final personalSessions = '12'.obs;

  final coachName = 'John Lee'.obs;
  final coachRole = 'Coach'.obs;

  // Fitness Test Data
  final fitnessTests = <Map<String, dynamic>>[
    {
      'discipline': 'Sprint 40m',
      'test1': '5.12 s',
      'test2': '5.05 s',
      'best': '5.05 s',
      'change': '-1.8%',
      'isNegative': true,
    },
    {
      'discipline': 'Beep test',
      'test1': '12.4',
      'test2': '13.1',
      'best': '13.5',
      'change': '+8.8%',
      'isNegative': false,
    },
    {
      'discipline': 'Endurance',
      'test1': '52 ml/kg',
      'test2': '54 ml/kg',
      'best': '55 ml/kg',
      'change': '+5.7%',
      'isNegative': false,
    },
  ].obs;

  // Stat Cards Data
  final statCards = <Map<String, String>>[
    {
      'value': '92%',
      'label': 'Training\nAttendance',
      'action': 'View',
    },
    {
      'value': '88%',
      'label': 'Match\nAttendance',
      'action': 'View',
    },
    {
      'value': '12',
      'label': 'Personal\nSessions',
      'action': 'View',
    },
  ].obs;

  // Injury and Medical Data
  final injuries = <String>['Hamstring strain'].obs;
  final medicalConditions = <String>['Hamstring strain'].obs;

  @override
  void onInit() {
    super.onInit();
    // Initialize any data here
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }

  // Methods
  void addFitnessTest() {
    // Logic to add fitness test
  }

  void addInjury() {
    // Logic to add injury
  }

  void viewAllFitnessTests() {
    // Logic to view all fitness tests
  }
}