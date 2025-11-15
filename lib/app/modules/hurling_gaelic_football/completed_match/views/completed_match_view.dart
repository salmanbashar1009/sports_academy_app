import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football/completed_match/views/tab/completed_match_lineout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../shared_widgets/custom_event_appbar.dart';
import '../../../../shared_widgets/dynamic_tab_bar.dart';
import '../controllers/completed_match_controller.dart';

class CompletedMatchView extends GetView<CompletedMatchController> {
  const CompletedMatchView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomEventAppbar(
        onBackPressed: () => Navigator.pop(context),
        title: 'vs Galway Hurling Club',
        showCheckmark: true,
        category: 'Soccer',
        matchType: 'League Match',
        status: 'Completed',
        dateTime: DateTime(2024, 10, 15, 02, 30),
        location: 'Pearse Stadium',
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: 10.h),
                  /// FINAL SCORE BOX
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.r),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: AppColors.textSecondary.withAlpha(20),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(10.r),
                        child: Column(
                          children: [
                            Text(
                              'Final Score',
                              style: TextStyle(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            SizedBox(height: 5.h),
                            Text(
                              '2 - 0',
                              style: TextStyle(
                                fontSize: 35.sp,
                                fontWeight: FontWeight.bold,
                                color: AppColors.blackOpacity,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 15.h),

                  /// TAB BAR
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.r),
                    child: Obx(
                          () => DynamicTabBar(
                        height: 48.h,
                        tabs: ['Lineout', 'Player Stats', 'Details Stats'],
                        selectedIndex: controller.selectedTabIndex.value,
                        onTabChanged: (index) {
                          controller.selectedTabIndex.value = index;
                        },
                      ),
                    ),
                  ),

                  SizedBox(height: 15.h),

                  /// TAB CONTENT
                  Obx(
                        () => _buildTabContent(controller.selectedTabIndex.value),
                  ),

                  SizedBox(height: 30.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Returns tab content based on selected index
  Widget _buildTabContent(int tabIndex) {
    switch (tabIndex) {
      case 0:
        return const CompletedMatchLineout();
      case 1:
        return const _LineoutTab();
      case 2:
        return const _InstructionTab();
      default:
        return const _DefaultTab();
    }
  }
}


/// TAB: Lineout
class _LineoutTab extends StatelessWidget {
  const _LineoutTab();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.r),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "Player Stats Here",
            style: TextStyle(fontSize: 16.sp),
          ),
          // Add your lineout content here
        ],
      ),
    );
  }
}

/// TAB: Instructions
class _InstructionTab extends StatelessWidget {
  const _InstructionTab();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.r),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "Details Stats Here",
            style: TextStyle(fontSize: 16.sp),
          ),
          // Add your instructions content here
        ],
      ),
    );
  }
}

/// DEFAULT TAB (Fallback)
class _DefaultTab extends StatelessWidget {
  const _DefaultTab();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.r),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'No content available',
            style: TextStyle(fontSize: 18.sp),
          ),
        ],
      ),
    );
  }
}