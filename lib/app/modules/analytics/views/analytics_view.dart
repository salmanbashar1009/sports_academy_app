
import 'package:bikelog_strive_app/app/modules/analytics/views/individual_analysis.dart';
import 'package:bikelog_strive_app/app/modules/analytics/views/widget/toggle_button.dart';
import 'package:fl_chart/fl_chart.dart';

import 'package:flutter/material.dart';

import 'package:get/get.dart';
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
          Obx(() {
            // Show loading indicator
            if (controller.isLoadingFitness.value) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: CircularProgressIndicator(
                    color: Color(0xFF2F7FA6),
                  ),
                ),
              );
            }

            // Show empty state
            if (controller.fitnessTests.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.fitness_center,
                        size: 64,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'No fitness data available',
                        style: context.textTheme.titleMedium!
                            .copyWith(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              );
            }


            // Show fitness tests list
            return SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Track average team performance across all test disciplines.',
                      style: context.textTheme.bodyLarge!.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 20),

                    // Line Chart
                    Container(
                      height: 300,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Color(0xFFFFFFFF),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Color(0xffF3F4F6)),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xff0000000d),
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          )
                        ],
                      ),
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
                                  final index = value.toInt();
                                  if (index >= 0 && index < controller.fitnessTests.length) {
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      child: Text(
                                        controller.fitnessTests[index].testName,
                                        style: TextStyle(
                                          color: Colors.grey,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    );
                                  }
                                  return Text('');
                                },
                              ),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                interval: 2,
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
                          maxX: controller.fitnessTests.length > 0 
                              ? (controller.fitnessTests.length - 1).toDouble() 
                              : 3,
                          minY: 0,
                          maxY: _getMaxY(controller.fitnessTests),
                          lineBarsData: [
                            // Blue line - Main data
                            LineChartBarData(
                              spots: _generateLineSpots(controller.fitnessTests),
                              isCurved: true,
                              color: const Color(0xFF4A90E2),
                              barWidth: 3,
                              isStrokeCapRound: true,
                              dotData: FlDotData(
                                show: true,
                                getDotPainter: (spot, percent, barData, index) {
                                  return FlDotCirclePainter(
                                    radius: 5,
                                    color: Colors.white,
                                    strokeWidth: 3,
                                    strokeColor: const Color(0xFF4A90E2),
                                  );
                                },
                              ),
                              belowBarData: BarAreaData(show: false),
                            ),
                          ],
                          lineTouchData: LineTouchData(
                            enabled: true,
                            touchTooltipData: LineTouchTooltipData(
                              getTooltipColor: (spot) => const Color(0xFF37474F),
                              getTooltipItems: (touchedSpots) {
                                return touchedSpots.map((spot) {
                                  final index = spot.x.toInt();
                                  if (index >= 0 && index < controller.fitnessTests.length) {
                                    return LineTooltipItem(
                                      controller.fitnessTests[index].average.toStringAsFixed(1),
                                      const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    );
                                  }
                                  return null;
                                }).toList();
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 24),

                    Text(
                      'Fitness Analytics',
                      style: context.textTheme.titleLarge!.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 16),
                    
                    // Fitness tests list
                    ListView.separated(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: controller.fitnessTests.length,
                      separatorBuilder: (context, index) => SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final test = controller.fitnessTests[index];
                        return Container(
                          padding: EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Color(0xFFFFFFFF),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Color(0xffF3F4F6)),
                            boxShadow: [
                              BoxShadow(
                                color: Color(0xff0000000d),
                                blurRadius: 10,
                                offset: Offset(0, 4),
                              )
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      test.testName,
                                      style: context.textTheme.titleMedium!.copyWith(
                                        color: Color(0xff1E546E),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Color(0xFF2F7FA6).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'Avg: ${test.average.toStringAsFixed(1)}',
                                      style: context.textTheme.bodyMedium!.copyWith(
                                        color: Color(0xff1E546E),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 12),
                              Divider(),
                              SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Average Result',
                                    style: context.textTheme.bodyMedium!.copyWith(
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  Text(
                                    test.average.toStringAsFixed(2),
                                    style: context.textTheme.bodyLarge!.copyWith(
                                      color: Color(0xff1E546E),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          }),

        ],
      ),
    );
  }

  // Helper methods for fitness chart
  List<FlSpot> _generateLineSpots(List fitnessTests) {
    if (fitnessTests.isEmpty) {
      return [FlSpot(0, 0)];
    }
    
    return fitnessTests.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value.average);
    }).toList();
  }

  double _getMaxY(List fitnessTests) {
    if (fitnessTests.isEmpty) {
      return 10;
    }
    
    final maxValue = fitnessTests
        .map((test) => test.average)
        .reduce((a, b) => a > b ? a : b);
    
    // Add 20% padding to max value
    return (maxValue * 1.2).ceilToDouble();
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
              // Show loading indicator
              if (controller.isLoading.value) {
                return Expanded(
                  child: Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF2F7FA6),
                    ),
                  ),
                );
              }

              return Expanded(
                child: ListView(
                  padding: EdgeInsets.all(16),
                  children: [
                    Text(
                      '📊 Analytics Dashboard',
                      style: context.textTheme.titleMedium,
                    ),
                    SizedBox(height: 10),

                    /// MATCH ATTENDANCE
                    _buildAttendanceChart(
                      context: context,
                      title: 'Match Attendance % by Player',
                      attendanceData: controller.matchAttendanceData,
                    ),

                    const SizedBox(height: 20),

                    /// GYM ATTENDANCE
                    _buildAttendanceChart(
                      context: context,
                      title: 'GYM Attendance % by Player',
                      attendanceData: controller.gymAttendanceData,
                    ),

                    const SizedBox(height: 20),

                    /// RECOVERY ATTENDANCE
                    _buildAttendanceChart(
                      context: context,
                      title: 'Recovery Attendance % by Player',
                      attendanceData: controller.recoveryAttendanceData,
                    ),

                    const SizedBox(height: 20),

                    /// TRAINING ATTENDANCE
                    _buildAttendanceChart(
                      context: context,
                      title: 'Training Attendance % by Player',
                      attendanceData: controller.trainingAttendanceData,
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
                          Obx(() {
                            // Calculate top contributors from all attendance data
                            // Matches players by ID and averages their attendance
                            if (controller.topContributors.isEmpty) {
                              return Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Text(
                                  'No data available',
                                  style: context.textTheme.bodyMedium!
                                      .copyWith(color: Colors.grey),
                                ),
                              );
                            }

                            return ListView.separated(
                              physics: NeverScrollableScrollPhysics(),
                              itemCount: controller.topContributors.length,
                              shrinkWrap: true,
                              itemBuilder: (context, index) {
                                final contributor = controller.topContributors[index];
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
                                        contributor.displayName,
                                        style: context.textTheme.bodyLarge,
                                      ),
                                      Text(
                                        '${index + 1}${_getOrdinalSuffix(index + 1)} (${contributor.overallAttendance.toInt()}%)',
                                        style: context.textTheme.bodyLarge,
                                      ),
                                    ],
                                  ),
                                );
                              },
                              separatorBuilder: (context, index) {
                                return SizedBox(height: 10);
                              },
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            } else {
              // Individual tab - fetch player list when first shown
              if (controller.playerList.isEmpty && !controller.isLoadingPlayers.value) {
                controller.fetchPlayerList();
              }

              return Expanded(
                child: Obx(() {
                  // Show loading indicator
                  if (controller.isLoadingPlayers.value) {
                    return Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF2F7FA6),
                      ),
                    );
                  }

                  // Show empty state
                  if (controller.playerList.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.people_outline,
                              size: 64,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'No players found',
                              style: context.textTheme.titleMedium!
                                  .copyWith(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  // Show player list
                  return ListView(
                    padding: EdgeInsets.all(16),
                    children: [
                      Text(
                        'Player List',
                        style: context.textTheme.titleMedium,
                      ),
                      SizedBox(height: 10),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          final player = controller.playerList[index];
                          return GestureDetector(
                            onTap: () {
                              Get.to(
                                () => IndividualAnalysisScreen(),
                                arguments: {
                                  'playerId': player.player.id,
                                  'playerName': player.displayName,
                                  'playerImageUrl': player.player.imageUrl,
                                },
                              );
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
                                leading: CircleAvatar(
                                  backgroundColor: Color(0xFF2F7FA6),
                                  backgroundImage: player.player.imageUrl != null &&
                                          player.player.imageUrl!.isNotEmpty
                                      ? NetworkImage(player.player.imageUrl!)
                                      : null,
                                  child: player.player.imageUrl == null ||
                                          player.player.imageUrl!.isEmpty
                                      ? Text(
                                          player.initials,
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        )
                                      : null,
                                ),
                                title: Text(
                                  player.displayName,
                                  style: context.textTheme.bodyLarge,
                                ),
                                subtitle: player.position != null
                                    ? Text(
                                        player.position!,
                                        style: context.textTheme.bodySmall!
                                            .copyWith(color: Colors.grey),
                                      )
                                    : null,
                              ),
                            ),
                          );
                        },
                        separatorBuilder: (context, index) {
                          return SizedBox(height: 10);
                        },
                        itemCount: controller.playerList.length,
                      ),
                    ],
                  );
                }),
              );
            }
          }),
        ],
      ),
    );
  }

  Widget _buildAttendanceChart({
    required BuildContext context,
    required String title,
    required RxList attendanceData,
  }) {
    return Obx(() {
      if (attendanceData.isEmpty) {
        return Container(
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
            children: [
              Text(
                title,
                style: context.textTheme.titleMedium,
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Text(
                  'No attendance data available',
                  style: context.textTheme.bodyMedium!
                      .copyWith(color: Colors.grey),
                ),
              ),
            ],
          ),
        );
      }

      return Container(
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
              title,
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
            SizedBox(
              height: 350,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: attendanceData.length * 120.0,
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: 100,
                      minY: 0,
                      barTouchData: BarTouchData(
                        enabled: true,
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipColor: (group) => Colors.black87,
                          tooltipPadding: const EdgeInsets.all(8),
                          tooltipMargin: 0,
                          getTooltipItem: (
                            group,
                            groupIndex,
                            rod,
                            rodIndex,
                          ) {
                            return BarTooltipItem(
                              '${attendanceData[groupIndex].displayName}\n${rod.toY.toInt()}%',
                              const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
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
                                  value.toInt() < attendanceData.length) {
                                return Padding(
                                  padding: const EdgeInsets.only(top: 12),
                                  child: Text(
                                    attendanceData[value.toInt()].displayName,
                                    style: const TextStyle(
                                      color: Color(0xFF666666),
                                      fontWeight: FontWeight.w500,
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
                            getTitlesWidget: (value, meta) {
                              return Text(
                                value.toInt().toString(),
                                style: const TextStyle(
                                  color: Color(0xFF999999),
                                  fontSize: 14,
                                ),
                              );
                            },
                          ),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: 20,
                        getDrawingHorizontalLine: (value) {
                          return FlLine(
                            color: const Color(0xFFCCCCCC),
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
                        attendanceData.length,
                        (index) => BarChartGroupData(
                          x: index,
                          barRods: [
                            BarChartRodData(
                              toY: attendanceData[index].attendancePercentage,
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFF2F7FA6),
                                  Color(0xFFFFFFFF),
                                ],
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                              ),
                              width: 60,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(8),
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
          ],
        ),
      );
    });
  }

  String _getOrdinalSuffix(int number) {
    if (number >= 11 && number <= 13) {
      return 'th';
    }
    switch (number % 10) {
      case 1:
        return 'st';
      case 2:
        return 'nd';
      case 3:
        return 'rd';
      default:
        return 'th';
    }
  }
}
