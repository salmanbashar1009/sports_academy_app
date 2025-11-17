import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AnalyticsController extends GetxController with GetSingleTickerProviderStateMixin {
  late TabController tabController;

  final isOverview = true.obs;

  final count = 0.obs;

<<<<<<< HEAD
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
=======

>>>>>>> 8e3bcc7198e50d29078f0975fd5c22f913f10d41

  void increment() => count.value++;


  final attendanceData = <PlayerAttendance>[
    PlayerAttendance('Isha', 95),
    PlayerAttendance('Ariful', 53),
    PlayerAttendance('Tariq', 62),
    PlayerAttendance('Sohan', 73),
    PlayerAttendance('Jack', 93),
    PlayerAttendance('Jack', 93),
  ].obs;


  ///fitness
  final touchedIndex = Rx<int?>(null);

  final List<FlSpot> blueLineData = [
    const FlSpot(0, 100),
    const FlSpot(1, 160),
    const FlSpot(1.5, 140),
    const FlSpot(2, 200),
    const FlSpot(3, 310),
    const FlSpot(3.5, 280),
  ];

  final List<FlSpot> yellowLineData = [
    const FlSpot(0, 20),
    const FlSpot(1, 80),
    const FlSpot(1.5, 50),
    const FlSpot(2, 120),
    const FlSpot(3, 220),
    const FlSpot(3.5, 160),
  ];

  final Map<int, String> labels = {
    1: '5.23s',
    2: '+2.3%',
    3: '-1.4%',
  };

  final Map<int, String> testNames = {
    0: 'Test 1',
    1: 'Test 1',
    2: 'Test 2',
    3: 'Test 3',
  };
}
class PlayerAttendance {
  final String name;
  final double percentage;

  PlayerAttendance(this.name, this.percentage);
}