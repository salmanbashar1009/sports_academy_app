import 'package:bikelog_strive_app/app/core/constants/app_images.dart';
import 'package:bikelog_strive_app/app/modules/analytics/views/individual_analysis.dart';
import 'package:bikelog_strive_app/app/modules/analytics/views/widget/toggle_button.dart';
import 'package:fl_chart/fl_chart.dart';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/utils.dart';
import '../controllers/analytics_controller.dart';

class AnalyticsView extends GetView<AnalyticsController> {
  const AnalyticsView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AnalyticsController());
    return Scaffold(
      // appBar: PreferredSize(
      //   preferredSize: Size.fromHeight(70.h),
      //   child: Utils.buildAppBarTitle(
      //     context: context,
      //     title: "Analytics",
      //     //iconPath: 'assets/images/analytics/analytics.png',
      //     iconPath: AppImages.analyticsLogo
      //
      //   ),
      // ),
      appBar: AppBar(
        centerTitle: true,
        title: Row(
          children: [
            // Image(image: AssetImage(AppImages.analyticsLogo,),height: 40,width: 40,),
            Text(
              'Analytics',
              style: context.textTheme.headlineSmall!.copyWith(
                color: Color(0xff2F7FA6),
              ),
            ),
          ],
        ),

        bottom: TabBar(
          padding: EdgeInsets.symmetric(horizontal: 15),
          dividerColor: Color(0xff6C7278),
          labelStyle: context.textTheme.bodyLarge!.copyWith(
            color: Color(0xff1E546E),
            fontWeight: FontWeight.w500,
          ),
          unselectedLabelStyle: context.textTheme.bodyLarge!.copyWith(
            color: Color(0xff6C7278),
            fontWeight: FontWeight.w500,
          ),
          indicator: BoxDecoration(
            color: Color(0xff2F7FA6).withAlpha(50),
            border: Border(
              bottom: BorderSide(
                color: Color(0xff1E546E),
                width: 2,
              ), // divider line
            ),
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          controller: controller.tabController,
          tabs: [
            Tab(text: 'Analytics'),
            Tab(text: 'Fitness Analytics'),
          ],
        ),
      ),

      body: TabBarView(
        controller: controller.tabController,
        children: [
          ///Analytics tab
          AnalyticTab(controller: controller),

          ///Fitness Analytics tab
          SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 10,vertical: 20),
              child: Column(
                children: [
                  Container(
                    
                    height: 300,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Color(0xFFFFFFFF),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Color(0xffF3F4F6)
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0xff0000000D)
                        )
                      ]
                    ),
                    child: SizedBox(
                      height: 300,
                      child: LineChart(
                        LineChartData(
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            horizontalInterval: 80,
                            getDrawingHorizontalLine: (value) {
                              return FlLine(
                                color: Colors.grey.shade200,
                                strokeWidth: 1,
                              );
                            },
                          ),
                          titlesData: FlTitlesData(
                            show: true,
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 32,
                                interval: 1,
                                getTitlesWidget: (value, meta) {
                                  const style = TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  );
                                  String text = '';
                                  switch (value.toInt()) {
                                    case 0:
                                      text = 'Test 1';
                                      break;
                                    case 2:
                                      text = 'Test 2';
                                      break;
                                    case 3:
                                      text = 'Test 3';
                                      break;
                                  }
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    child: Text(text, style: style),
                                  );
                                },
                              ),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                interval: 80,
                                reservedSize: 42,
                                getTitlesWidget: (value, meta) {
                                  return Text(
                                    value.toInt().toString(),
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          minX: 0,
                          maxX: 3.5,
                          minY: 0,
                          maxY: 320,
                          lineBarsData: [
                            // Blue line
                            LineChartBarData(
                              spots: controller.blueLineData,
                              isCurved: true,
                              color: const Color(0xFF4A90E2),
                              barWidth: 3,
                              isStrokeCapRound: true,
                              dotData: FlDotData(
                                show: true,
                                getDotPainter: (spot, percent, barData, index) {
                                  if (index == 1 || index == 2 || index == 4) {
                                    return FlDotCirclePainter(
                                      radius: 5,
                                      color: Colors.white,
                                      strokeWidth: 3,
                                      strokeColor: const Color(0xFF4A90E2),
                                    );
                                  }
                                  return FlDotCirclePainter(
                                    radius: 0,
                                    color: Colors.transparent,
                                  );
                                },
                              ),
                              belowBarData: BarAreaData(show: false),
                            ),
                            // Yellow line
                            LineChartBarData(
                              spots: controller.yellowLineData,
                              isCurved: true,
                              color: const Color(0xFFFFC107),
                              barWidth: 3,
                              isStrokeCapRound: true,
                              dotData: FlDotData(
                                show: true,
                                getDotPainter: (spot, percent, barData, index) {
                                  if (index == 1 || index == 2 || index == 4) {
                                    return FlDotCirclePainter(
                                      radius: 5,
                                      color: Colors.white,
                                      strokeWidth: 3,
                                      strokeColor: const Color(0xFFFFC107),
                                    );
                                  }
                                  return FlDotCirclePainter(
                                    radius: 0,
                                    color: Colors.transparent,
                                  );
                                },
                              ),
                              belowBarData: BarAreaData(show: false),
                            ),
                          ],
                          lineTouchData: LineTouchData(
                            enabled: true,
                            touchTooltipData: LineTouchTooltipData(
                              getTooltipColor: (spot) =>
                                  const Color(0xFF37474F),
                              // tooltipRoundedCorners: BorderRadius.circular(8),
                              getTooltipItems: (touchedSpots) {
                                return touchedSpots.map((spot) {
                                  String label = '';
                                  if (spot.x == 1) label = '5.23s';
                                  if (spot.x == 2) label = '+2.3%';
                                  if (spot.x == 4) label = '-1.4%';
              
                                  if (label.isEmpty) return null;
              
                                  return LineTooltipItem(
                                    label,
                                    const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  );
                                }).toList();
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 10,),
                  Container(
                 
                   
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                        color: Color(0xFFFFFFFF),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: Color(0xffF3F4F6)
                        ),
                        boxShadow: [
                          BoxShadow(
                              color: Color(0xff0000000D)
                          )
                        ]
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                       Row(
                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                         children: [
                           Text('Test 1',style: context.textTheme.bodyMedium!.copyWith(color: Color(0xff1E546E)),),
                           Text('Sprint',style: context.textTheme.bodyMedium!.copyWith(color: Color(0xff1E546E)),),
                           Text('Average Result',style: context.textTheme.bodyMedium!.copyWith(color: Color(0xff1E546E)),),
                         ],
                       ),
                       SizedBox(height: 10,),
                       Row(
                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                         children: [
                           Text('Average Result',style: context.textTheme.bodyMedium!.copyWith(color: Color(0xff1E546E)),),
                           Text('5.23 s',style: context.textTheme.bodyMedium!.copyWith(color: Color(0xff1E546E)),),
                         ],
                       ),
                        SizedBox(height: 10,),
                        Divider(),
                        SizedBox(height: 10,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Team Change',style: context.textTheme.bodyMedium!.copyWith(color: Color(0xff1E546E)),),
                            Text('Top Performer',style: context.textTheme.bodyMedium!.copyWith(color: Color(0xff1E546E)),),
                          ],
                        ),
                        SizedBox(height: 10,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('-',style: context.textTheme.bodyMedium!.copyWith(color: Color(0xff1E546E)),),
                            Text('Liam K',style: context.textTheme.bodyMedium!.copyWith(color: Color(0xff1E546E)),),
                          ],
                        ),
                        SizedBox(height: 10,),
                        Divider(),
                        SizedBox(height: 10,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Test 1',style: context.textTheme.bodyMedium!.copyWith(color: Color(0xff1E546E)),),
                            Text('Sprint',style: context.textTheme.bodyMedium!.copyWith(color: Color(0xff1E546E)),),
                            Text('Average Result',style: context.textTheme.bodyMedium!.copyWith(color: Color(0xff1E546E)),),
                          ],
                        ),
                        SizedBox(height: 10,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Average Result',style: context.textTheme.bodyMedium!.copyWith(color: Color(0xff1E546E)),),
                            Text('5.23 s',style: context.textTheme.bodyMedium!.copyWith(color: Color(0xff1E546E)),),
                          ],
                        ),
                        SizedBox(height: 10,),
                        Divider(),
                        SizedBox(height: 10,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Team Change',style: context.textTheme.bodyMedium!.copyWith(color: Color(0xff1E546E)),),
                            Text('Top Performer',style: context.textTheme.bodyMedium!.copyWith(color: Color(0xff1E546E)),),
                          ],
                        ),
                        SizedBox(height: 10,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('-',style: context.textTheme.bodyMedium!.copyWith(color: Color(0xff1E546E)),),
                            Text('Liam K',style: context.textTheme.bodyMedium!.copyWith(color: Color(0xff1E546E)),),
                          ],
                        ),
              
                      ],
                    ),
                  ),
                  SizedBox(height: 40,),

                ],
              ),
            ),
          ),

        ],
      ),
    );
  }
}

class AnalyticTab extends StatelessWidget {
  const AnalyticTab({
    super.key,
    required this.controller,
  });

  final AnalyticsController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 100.0),
      child: Column(
        children: [
          SizedBox(height: 10),
          AnalyticsToggleButtonWidget(controller: controller),
          SizedBox(height: 10),
          Obx(() {
            if (controller.isOverview.value) {
              return Expanded(
                child: ListView(
                  padding: EdgeInsets.all(16),
                  children: [
                    Text(
                      '📊 Analytics Dashboard',
                      style: context.textTheme.titleMedium,
                    ),
                    SizedBox(height: 10),

                    ///ANALYTICS
                    Container(
                      // margin: const EdgeInsets.all(24),
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Color(0xFF2F7FA6).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Match Attendance % by Player',
                            style: context.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 60,
                                height: 20,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF2F7FA6),
                                      Color(0xFFFFFFFF),
                                    ],
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                  ),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Text(
                                'Attendance %',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Color(0xFF555555),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Obx(
                            () => SizedBox(
                              height: 350,
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: SizedBox(
                                  width:
                                      controller.attendanceData.length *
                                      120.0,
                                  child: BarChart(
                                    BarChartData(
                                      alignment:
                                          BarChartAlignment.spaceAround,
                                      maxY: 100,
                                      minY: 0,
                                      barTouchData: BarTouchData(
                                        enabled: true,
                                        touchTooltipData: BarTouchTooltipData(
                                          getTooltipColor: (group) =>
                                              Colors.black87,
                                          tooltipPadding:
                                              const EdgeInsets.all(8),
                                          tooltipMargin: 0,
                                          getTooltipItem:
                                              (
                                                group,
                                                groupIndex,
                                                rod,
                                                rodIndex,
                                              ) {
                                                return BarTooltipItem(
                                                  '${controller.attendanceData[groupIndex].name}\n${rod.toY.toInt()}%',
                                                  const TextStyle(
                                                    color: Colors.white,
                                                    fontWeight:
                                                        FontWeight.bold,
                                                    fontSize: 14,
                                                  ),
                                                );
                                              },
                                        ),
                                      ),
                                      titlesData: FlTitlesData(
                                        show: true,
                                        bottomTitles: AxisTitles(
                                          sideTitles: SideTitles(
                                            showTitles: true,
                                            getTitlesWidget: (value, meta) {
                                              if (value.toInt() >= 0 &&
                                                  value.toInt() <
                                                      controller
                                                          .attendanceData
                                                          .length) {
                                                return Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                        top: 12,
                                                      ),
                                                  child: Text(
                                                    controller
                                                        .attendanceData[value
                                                            .toInt()]
                                                        .name,
                                                    style:
                                                        const TextStyle(
                                                          color: Color(
                                                            0xFF666666,
                                                          ),
                                                          fontWeight:
                                                              FontWeight
                                                                  .w500,
                                                          fontSize: 16,
                                                        ),
                                                  ),
                                                );
                                              }
                                              return const Text('');
                                            },
                                            reservedSize: 40,
                                          ),
                                        ),
                                        leftTitles: AxisTitles(
                                          sideTitles: SideTitles(
                                            showTitles: true,
                                            reservedSize: 40,
                                            interval: 20,
                                            getTitlesWidget:
                                                (value, meta) {
                                                  return Text(
                                                    value
                                                        .toInt()
                                                        .toString(),
                                                    style:
                                                        const TextStyle(
                                                          color: Color(
                                                            0xFF999999,
                                                          ),
                                                          fontSize: 14,
                                                        ),
                                                  );
                                                },
                                          ),
                                        ),
                                        topTitles: const AxisTitles(
                                          sideTitles: SideTitles(
                                            showTitles: false,
                                          ),
                                        ),
                                        rightTitles: const AxisTitles(
                                          sideTitles: SideTitles(
                                            showTitles: false,
                                          ),
                                        ),
                                      ),
                                      gridData: FlGridData(
                                        show: true,
                                        drawVerticalLine: false,
                                        horizontalInterval: 20,
                                        getDrawingHorizontalLine:
                                            (value) {
                                              return FlLine(
                                                color: const Color(
                                                  0xFFCCCCCC,
                                                ),
                                                strokeWidth: 1,
                                              );
                                            },
                                      ),
                                      borderData: FlBorderData(
                                        show: true,
                                        border: const Border(
                                          left: BorderSide(
                                            color: Color(0xFF999999),
                                            width: 1,
                                          ),
                                          bottom: BorderSide(
                                            color: Color(0xFF999999),
                                            width: 1,
                                          ),
                                        ),
                                      ),
                                      barGroups: List.generate(
                                        controller.attendanceData.length,
                                        (index) => BarChartGroupData(
                                          x: index,
                                          barRods: [
                                            BarChartRodData(
                                              toY: controller
                                                  .attendanceData[index]
                                                  .percentage,
                                              gradient:
                                                  const LinearGradient(
                                                    colors: [
                                                      Color(0xFF2F7FA6),
                                                      Color(0xFFFFFFFF),
                                                    ],
                                                    begin: Alignment
                                                        .bottomCenter,
                                                    end: Alignment
                                                        .topCenter,
                                                  ),
                                              width: 60,
                                              borderRadius:
                                                  const BorderRadius.vertical(
                                                    top: Radius.circular(
                                                      8,
                                                    ),
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    ///TRAINING ATTENDANCE
                    Container(
                      // margin: const EdgeInsets.all(24),
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Color(0xFF2F7FA6).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Traning Attendance % by Player',
                            style: context.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 60,
                                height: 20,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF2F7FA6),
                                      Color(0xFFFFFFFF),
                                    ],
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                  ),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Text(
                                'Attendance %',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Color(0xFF555555),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Obx(
                            () => SizedBox(
                              height: 400,
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: SizedBox(
                                  width:
                                      controller.attendanceData.length *
                                      120.0,
                                  child: BarChart(
                                    BarChartData(
                                      alignment:
                                          BarChartAlignment.spaceAround,
                                      maxY: 100,
                                      minY: 0,
                                      barTouchData: BarTouchData(
                                        enabled: true,
                                        touchTooltipData: BarTouchTooltipData(
                                          getTooltipColor: (group) =>
                                              Colors.black87,
                                          tooltipPadding:
                                              const EdgeInsets.all(8),
                                          tooltipMargin: 0,
                                          getTooltipItem:
                                              (
                                                group,
                                                groupIndex,
                                                rod,
                                                rodIndex,
                                              ) {
                                                return BarTooltipItem(
                                                  '${controller.attendanceData[groupIndex].name}\n${rod.toY.toInt()}%',
                                                  const TextStyle(
                                                    color: Colors.white,
                                                    fontWeight:
                                                        FontWeight.bold,
                                                    fontSize: 14,
                                                  ),
                                                );
                                              },
                                        ),
                                      ),
                                      titlesData: FlTitlesData(
                                        show: true,
                                        bottomTitles: AxisTitles(
                                          sideTitles: SideTitles(
                                            showTitles: true,
                                            getTitlesWidget: (value, meta) {
                                              if (value.toInt() >= 0 &&
                                                  value.toInt() <
                                                      controller
                                                          .attendanceData
                                                          .length) {
                                                return Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                        top: 12,
                                                      ),
                                                  child: Text(
                                                    controller
                                                        .attendanceData[value
                                                            .toInt()]
                                                        .name,
                                                    style:
                                                        const TextStyle(
                                                          color: Color(
                                                            0xFF666666,
                                                          ),
                                                          fontWeight:
                                                              FontWeight
                                                                  .w500,
                                                          fontSize: 16,
                                                        ),
                                                  ),
                                                );
                                              }
                                              return const Text('');
                                            },
                                            reservedSize: 40,
                                          ),
                                        ),
                                        leftTitles: AxisTitles(
                                          sideTitles: SideTitles(
                                            showTitles: true,
                                            reservedSize: 40,
                                            interval: 20,
                                            getTitlesWidget:
                                                (value, meta) {
                                                  return Text(
                                                    value
                                                        .toInt()
                                                        .toString(),
                                                    style:
                                                        const TextStyle(
                                                          color: Color(
                                                            0xFF999999,
                                                          ),
                                                          fontSize: 14,
                                                        ),
                                                  );
                                                },
                                          ),
                                        ),
                                        topTitles: const AxisTitles(
                                          sideTitles: SideTitles(
                                            showTitles: false,
                                          ),
                                        ),
                                        rightTitles: const AxisTitles(
                                          sideTitles: SideTitles(
                                            showTitles: false,
                                          ),
                                        ),
                                      ),
                                      gridData: FlGridData(
                                        show: true,
                                        drawVerticalLine: false,
                                        horizontalInterval: 20,
                                        getDrawingHorizontalLine:
                                            (value) {
                                              return FlLine(
                                                color: const Color(
                                                  0xFFCCCCCC,
                                                ),
                                                strokeWidth: 1,
                                              );
                                            },
                                      ),
                                      borderData: FlBorderData(
                                        show: true,
                                        border: const Border(
                                          left: BorderSide(
                                            color: Color(0xFF999999),
                                            width: 1,
                                          ),
                                          bottom: BorderSide(
                                            color: Color(0xFF999999),
                                            width: 1,
                                          ),
                                        ),
                                      ),
                                      barGroups: List.generate(
                                        controller.attendanceData.length,
                                        (index) => BarChartGroupData(
                                          x: index,
                                          barRods: [
                                            BarChartRodData(
                                              toY: controller
                                                  .attendanceData[index]
                                                  .percentage,
                                              gradient:
                                                  const LinearGradient(
                                                    colors: [
                                                      Color(0xFF2F7FA6),
                                                      Color(0xFFFFFFFF),
                                                    ],
                                                    begin: Alignment
                                                        .bottomCenter,
                                                    end: Alignment
                                                        .topCenter,
                                                  ),
                                              width: 60,
                                              borderRadius:
                                                  const BorderRadius.vertical(
                                                    top: Radius.circular(
                                                      8,
                                                    ),
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Color(0xFF2F7FA6).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Top Contributors',
                            style: context.textTheme.titleMedium,
                          ),
                          SizedBox(height: 10),
                          ListView.separated(
                            physics: NeverScrollableScrollPhysics(),
                            itemCount: 3,
                            shrinkWrap: true,
                            itemBuilder: (context, index) {
                              return Container(
                                padding: EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Color(
                                    0xFF2F7FA6,
                                  ).withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(
                                        0.1,
                                      ),
                                      blurRadius: 20,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Isha Ahmed',
                                      style: context.textTheme.bodyLarge,
                                    ),
                                    Text(
                                      '1st',
                                      style: context.textTheme.bodyLarge,
                                    ),
                                  ],
                                ),
                              );
                            },
                            separatorBuilder: (context, index) {
                              return SizedBox(height: 10);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            } else {
              return Expanded(
                child: ListView(
                  padding: EdgeInsets.all(16),
                  children: [
                    Text(
                      'Player List',
                      style: context.textTheme.titleMedium,
                    ),
                    SizedBox(height: 10),
                    // Add your individual widgets here
                    ListView.separated(
                      shrinkWrap: true,
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () {
                            Get.to(IndividualAnalysisScreen());
                          },
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Color(0xFF2F7FA6).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: ListTile(
                              leading: CircleAvatar(),
                              title: Text(
                                'Emma Wilson',
                                style: context.textTheme.bodyLarge,
                              ),
                              subtitle: Text(
                                'Midfielder',
                                style: context.textTheme.bodySmall!
                                    .copyWith(color: Colors.grey),
                              ),
                            ),
                          ),
                        );
                      },
                      separatorBuilder: (context, index) {
                        return SizedBox(height: 10);
                      },
                      itemCount: 3,
                    ),
                  ],
                ),
              );
            }
          }),
        ],
      ),
    );
  }
}
