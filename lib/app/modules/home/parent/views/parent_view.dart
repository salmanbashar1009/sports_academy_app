import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/stat_card.dart';
import 'package:bikelog_strive_app/app/modules/home/player/views/widgets/upcoming_sessions_section.dart';
import 'package:bikelog_strive_app/app/modules/home/player/views/widgets/upcoming_matches_section.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dart:async';

import 'package:get/get.dart';

import '../controllers/parent_controller.dart';

class ParentView extends StatefulWidget {
  const ParentView({super.key});

  @override
  State<ParentView> createState() => _ParentViewState();
}

class _ParentViewState extends State<ParentView> {
  late Timer _countdownTimer;

  @override
  void initState() {
    super.initState();
    _startCountdownTimer();
  }

  void _startCountdownTimer() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer.cancel();
    super.dispose();
  }

  String _getTimeUntilNextSession(DateTime? nextSessionTime) {
    if (nextSessionTime == null) return 'No sessions';

    final duration = nextSessionTime.difference(DateTime.now());

    final days = duration.inDays;
    final hours = duration.inHours.remainder(24);
    final minutes = duration.inMinutes.remainder(60);

    if (days > 0) {
      return '${days}d ${hours}h ${minutes}m';
    } else if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else if (minutes > 0) {
      return '${minutes}m';
    } else {
      return 'Soon';
    }
  }

  @override
  Widget build(BuildContext context) {
    // Ensure controller is registered
    if (!Get.isRegistered<ParentController>()) {
      Get.put(ParentController());
    }

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(60.h),
        child: Material(
          color: Colors.white,
          elevation: 2,
          child: SafeArea(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: GetBuilder<ParentController>(
                builder: (controller) {
                  // Get next upcoming session (only future sessions)
                  final allUpcoming = controller.upcomingSessions.toList();

                  allUpcoming.sort((a, b) => a.dateTime.compareTo(b.dateTime));

                  final nextSession = allUpcoming.isNotEmpty
                      ? allUpcoming.first
                      : null;

                  // Get live countdown time until next session
                  final timeUntilNext = _getTimeUntilNextSession(
                    nextSession?.dateTime,
                  );

                  // Get parent name
                  final parentName =
                      '${controller.firstName.value} ${controller.lastName.value}'
                          .trim();
                  final displayName = parentName.isNotEmpty
                      ? parentName
                      : 'Parent';

                  return Row(
                    children: [
                      CircleAvatar(
                        radius: 25.r,
                        backgroundColor: Colors.white,
                        child: CircleAvatar(
                          radius: 30.r,
                          backgroundImage:
                              Utils.isValidImageUrl(
                                controller.profileImageUrl.value,
                              )
                              ? NetworkImage(controller.profileImageUrl.value)
                              : null,
                          child:
                              !Utils.isValidImageUrl(
                                controller.profileImageUrl.value,
                              )
                              ? Icon(
                                  Icons.person,
                                  size: 40.r,
                                  color: Colors.grey,
                                )
                              : null,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName,
                            style: TextStyle(
                              color: Color(0xFF222222),
                              fontSize: 24.sp,
                              fontWeight: FontWeight.w600,
                              fontFamily: "Poppins",
                            ),
                          ),
                          Text(
                            timeUntilNext,
                            style: TextStyle(
                              color: Color(0xFF697282),
                              fontSize: 10.sp,
                              fontFamily: "Poppins",
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => Get.toNamed('/notification'),
                        child: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: Color(0xFFBABABB),
                            borderRadius: BorderRadius.circular(10.r),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 8.r,
                                offset: Offset(0, 4.h),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.notifications_none,
                            size: 20.r,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),

      body: RefreshIndicator(
        onRefresh: () async {
          final controller = Get.find<ParentController>();
          await controller.fetchAllSessions();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              SizedBox(height: 10.h),

              /// attendance summary title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '🤾‍♀️Attendance Summary',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 10.h),

              /// stat tiles row : show data based on the user role
              StatCardRow(),
              SizedBox(height: 30.h),

              ///Upcoming match block
              const UpcomingMatchesSection(),
              // SizedBox(height: 30.h),
              Padding(
                padding: EdgeInsetsGeometry.all(15),
                child: Text(
                  'Sesstions Summary',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              /// Session Tabs Slider
              GetX<ParentController>(
                builder: (controller) {
                  return Container(
                    padding: const EdgeInsets.all(4.0),
                    margin: const EdgeInsets.symmetric(horizontal: 15),
                    decoration: BoxDecoration(
                      color: AppColors.whiteOpacity.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(30.0),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        _buildTab(
                          context,
                          label: 'Upcoming',
                          isSelected:
                              controller.selectedTab.value ==
                              ParentSessionTab.upcoming,
                          onTap: () => controller.setSelectedTab(
                            ParentSessionTab.upcoming,
                          ),
                        ),
                        _buildTab(
                          context,
                          label: 'Completed',
                          isSelected:
                              controller.selectedTab.value ==
                              ParentSessionTab.completed,
                          onTap: () => controller.setSelectedTab(
                            ParentSessionTab.completed,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              SizedBox(height: 20.h),

              ///Completed session block
              // const CompletedSessionsSection(),
              SizedBox(height: 100.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTab(
    BuildContext context, {
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final Color backgroundColor = isSelected
        ? AppColors.primaryColor
        : AppColors.transparent;
    final Color contentColor = isSelected
        ? AppColors.textColor
        : AppColors.lightGreyColor;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 40.0.h,
          padding: EdgeInsets.symmetric(horizontal: 10.0.w),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(30.0.r),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      spreadRadius: 0,
                      blurRadius: 5,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: contentColor,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                fontSize: 14.sp,
                fontFamily: "Poppins",
              ),
            ),
          ),
        ),
      ),
    );
  }
}
