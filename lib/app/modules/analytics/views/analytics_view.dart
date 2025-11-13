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
            Text('Analytics',style: context.textTheme.headlineSmall!.copyWith(
              color: Color(0xff2F7FA6)
            ),)
          ],
        ),

      bottom: TabBar(
        padding: EdgeInsets.symmetric(horizontal: 15),
        dividerColor: Color(0xff6C7278),
        labelStyle: context.textTheme.bodyLarge!.copyWith(
          color: Color(0xff1E546E),
          fontWeight: FontWeight.w500
        ),
        unselectedLabelStyle: context.textTheme.bodyLarge!.copyWith(
            color: Color(0xff6C7278),
            fontWeight: FontWeight.w500
        ),
        indicator: BoxDecoration(
          color: Color(0xff2F7FA6).withAlpha(50),
          border: Border(
            bottom: BorderSide(color: Color(0xff1E546E), width: 2), // divider line
          ),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        controller: controller.tabController,
        tabs:  [
          Tab(text: 'Analytics',),
          Tab(text: 'Fitness Analytics'),
        ],
      ),
    ),

    body: TabBarView(

    controller: controller.tabController,
    children:  [

      ///Analytics tab
    Padding(
      padding: const EdgeInsets.only(bottom: 100.0),
      child: Column(
        children: [
          SizedBox(
            height: 10,
          ),
          AnalyticsToggleButtonWidget(controller: controller),
          SizedBox(height: 10,),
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
                            style: context.textTheme.titleMedium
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
                                  width: controller.attendanceData.length * 120.0,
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
                                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                                            return BarTooltipItem(
                                              '${controller.attendanceData[groupIndex].name}\n${rod.toY.toInt()}%',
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
                                                  value.toInt() < controller.attendanceData.length) {
                                                return Padding(
                                                  padding: const EdgeInsets.only(top: 12),
                                                  child: Text(
                                                    controller.attendanceData[value.toInt()].name,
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
                                          left: BorderSide(color: Color(0xFF999999), width: 1),
                                          bottom: BorderSide(color: Color(0xFF999999), width: 1),
                                        ),
                                      ),
                                      barGroups: List.generate(
                                        controller.attendanceData.length,
                                            (index) => BarChartGroupData(
                                          x: index,
                                          barRods: [
                                            BarChartRodData(
                                              toY: controller.attendanceData[index].percentage,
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
                              style: context.textTheme.titleMedium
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
                                  width: controller.attendanceData.length * 120.0,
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
                                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                                            return BarTooltipItem(
                                              '${controller.attendanceData[groupIndex].name}\n${rod.toY.toInt()}%',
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
                                                  value.toInt() < controller.attendanceData.length) {
                                                return Padding(
                                                  padding: const EdgeInsets.only(top: 12),
                                                  child: Text(
                                                    controller.attendanceData[value.toInt()].name,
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
                                          left: BorderSide(color: Color(0xFF999999), width: 1),
                                          bottom: BorderSide(color: Color(0xFF999999), width: 1),
                                        ),
                                      ),
                                      barGroups: List.generate(
                                        controller.attendanceData.length,
                                            (index) => BarChartGroupData(
                                          x: index,
                                          barRods: [
                                            BarChartRodData(
                                              toY: controller.attendanceData[index].percentage,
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
                          Text('Top Contributors',style:
                            context.textTheme.titleMedium,),
                          SizedBox(height: 10,),
                        ListView.separated(
                          physics: NeverScrollableScrollPhysics(),
                            itemCount: 3,
                          shrinkWrap: true,
                          itemBuilder: (context,index){
                          return   Container(
                            padding: EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Color(0xFF2F7FA6).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Isha Ahmed',style: context.textTheme.bodyLarge,),
                                Text('1st',style: context.textTheme.bodyLarge,)
                              ],
                            ),

                          );
                        }, separatorBuilder: (context,index){
                          return  SizedBox(height: 10,);
                        }, )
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
                       itemBuilder: (context,index){
                     return  GestureDetector(
                       onTap: (){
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
                           title: Text('Emma Wilson',style: context.textTheme.bodyLarge,),
                           subtitle: Text('Midfielder',style: context.textTheme.bodySmall!.copyWith(
                               color: Colors.grey
                           ),),
                         ),
                       ),
                     );
                   }, separatorBuilder: (context,index){
                     return  SizedBox(height: 10,);
                   }, itemCount: 3
                   )

                  ],
                ),
              );
            }
          }),
        ],

      ),
    ),

    ///Fitness Analytics tab
    Center(child: Text('Fitness Analytics Content Goes Here')),
    ],
    ),
    );
  }
}
