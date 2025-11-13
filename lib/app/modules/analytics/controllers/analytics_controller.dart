import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AnalyticsController extends GetxController with GetSingleTickerProviderStateMixin {
  late TabController tabController;

  final isOverview = true.obs;

  final count = 0.obs;

  @override
  void onInit() {
    super.onInit();
    tabController = TabController(length: 2, vsync: this);
  }

  @override
  void onClose() {
    tabController.dispose();
    super.onClose();
  }

  void increment() => count.value++;


  final attendanceData = <PlayerAttendance>[
    PlayerAttendance('Isha', 95),
    PlayerAttendance('Ariful', 53),
    PlayerAttendance('Tariq', 62),
    PlayerAttendance('Sohan', 73),
    PlayerAttendance('Jack', 93),
    PlayerAttendance('Jack', 93),
  ].obs;
}
class PlayerAttendance {
  final String name;
  final double percentage;

  PlayerAttendance(this.name, this.percentage);
}