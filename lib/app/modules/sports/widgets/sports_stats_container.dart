import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/sports/widgets/yes_no_toggle_switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'single_counter.dart';
import 'double_counter.dart';
import 'stats_section.dart';

class SportsStatsContainer extends StatefulWidget {
  const SportsStatsContainer({super.key});

  @override
  State<SportsStatsContainer> createState() => _SportsStatsContainerState();
}

class _SportsStatsContainerState extends State<SportsStatsContainer> {
  int openPlayGoals = 0;
  int freeGoals = 0;
  int penalty = 0;
  int openPlayPointsScored = 0;
  int freePointsScored = 0;
  int hurlingFootball = 0;
  int assists = 0;
  int lostPossession = 0;
  int tackles = 0;
  int wides = 0;

  // Create separate controllers with unique tags
  late YesNoToggleController redController;
  late YesNoToggleController yellowController;

  @override
  void initState() {
    super.initState();
    // Initialize controllers with unique tags
    redController = Get.put(YesNoToggleController(), tag: 'redCards');
    yellowController = Get.put(YesNoToggleController(), tag: 'yellowCards');
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            StatsSection(
              title: 'Goals',
              children: [
                DoubleCounter(
                  label1: 'Open Play',
                  value1: openPlayGoals,
                  onChanged1: (val) => setState(() => openPlayGoals = val),
                  label2: 'Free',
                  value2: freeGoals,
                  onChanged2: (val) => setState(() => freeGoals = val),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            StatsSection(
              title: 'Penalty',
              children: [
                SingleCounter(
                  value: penalty,
                  onChanged: (val) => setState(() => penalty = val),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10.0),
              child: Divider(thickness: 1, color: Colors.black.withAlpha(26)),
            ),
            StatsSection(
              title: 'Points Scored',
              children: [
                DoubleCounter(
                  label1: 'Open Play',
                  value1: openPlayPointsScored,
                  onChanged1: (val) =>
                      setState(() => openPlayPointsScored = val),
                  label2: 'Free',
                  value2: freePointsScored,
                  onChanged2: (val) => setState(() => freePointsScored = val),
                ),
              ],
            ),
            SizedBox(height: 16),
            StatsSection(
              title: 'Hurling/Football',
              children: [
                SingleCounter(
                  value: hurlingFootball,
                  onChanged: (val) => setState(() => hurlingFootball = val),
                ),
              ],
            ),
            SizedBox(height: 16),
            DoubleCounter(
              label1: 'Open Play',
              value1: openPlayPointsScored,
              onChanged1: (val) => setState(() => openPlayPointsScored = val),
              label2: 'Free',
              value2: freePointsScored,
              onChanged2: (val) => setState(() => freePointsScored = val),
            ),
            DoubleCounter(
              label1: 'Open Play',
              value1: openPlayPointsScored,
              onChanged1: (val) => setState(() => openPlayPointsScored = val),
              label2: 'Free',
              value2: freePointsScored,
              onChanged2: (val) => setState(() => freePointsScored = val),
            ),
            DoubleCounter(
              label1: 'Open Play',
              value1: openPlayPointsScored,
              onChanged1: (val) => setState(() => openPlayPointsScored = val),
              label2: 'Free',
              value2: freePointsScored,
              onChanged2: (val) => setState(() => freePointsScored = val),
            ),
            // Yellow and Red Cards Row - FIXED
            SizedBox(height: 10.h),
            Row(
              children: [
                // Yellow Cards
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Yellow Cards',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textColor,
                        ),
                      ),
                      SizedBox(height: 5.h),
                      YesNoToggleSwitch(
                        controller: yellowController,
                        backgroundColor: const Color(0xFF2F7FA6), // Yellow
                        onChanged: (value) {
                          debugPrint(
                            'Yellow Card Selected: ${value ? "Yes" : "No"}',
                          );
                        },
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 10.w),
                // Red Cards
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Red Cards',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textColor,
                        ),
                      ),
                      SizedBox(height: 5.h),
                      YesNoToggleSwitch(
                        controller: redController,
                        backgroundColor: const Color(0xFF2F7FA6), // Red
                        onChanged: (value) {
                          debugPrint(
                            'Red Card Selected: ${value ? "Yes" : "No"}',
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    // Dispose controllers when the widget is disposed
    Get.delete<YesNoToggleController>(tag: 'redCards');
    Get.delete<YesNoToggleController>(tag: 'yellowCards');
    super.dispose();
  }
}
