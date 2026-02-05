import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../controllers/session_details_controller.dart';

class PlayerSessionDetailsView extends StatelessWidget {
  final String sessionId;

  const PlayerSessionDetailsView({super.key, required this.sessionId});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SessionDetailsController());
    debugPrint(
      '🎬 PlayerSessionDetailsView built with sessionId: "$sessionId"',
    );

    // Fetch session details when view loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (sessionId.isEmpty) {
        debugPrint('❌ Session ID is empty when fetching!');
      } else {
        debugPrint('✅ Fetching session details for ID: "$sessionId"');
      }
      controller.fetchSessionDetails(sessionId);
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Session Details'),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leadingWidth: 70.r, // 🔴 key fix (default is 56)
        leading: Align(
          alignment: Alignment.centerRight, // pulls button closer
          child: Container(
            width: 60.w,
            height: 60.h,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              icon: Icon(Icons.arrow_back, size: 24.r, color: Colors.black),
              onPressed: () => Get.back(),
            ),
          ),
        ),
      ),

      body: Obx(() {
        if (controller.isLoading.value &&
            controller.sessionData.value == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final session = controller.sessionData.value;
        if (session == null) {
          return const Center(child: Text('Failed to load session details'));
        }

        return SingleChildScrollView(
          child: Column(
            children: [
              // Session Details Card
              Padding(
                padding: EdgeInsets.all(16.w),
                child: Card(
                  elevation: 2,
                  child: Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title
                        Text(
                          'vs ${session['opponentTeamName'] ?? session['opponent'] ?? 'Opponent'}',
                          style: TextStyle(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 16.h),

                        // Dynamic Details - Display all non-null, non-array fields
                        ..._buildDetailsList(session, controller),
                      ],
                    ),
                  ),
                ),
              ),

              // Attendance Section
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Card(
                  elevation: 2,
                  child: Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your Attendance',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 16.h),

                        // Check if session is completed (past date)
                        Obx(() {
                          final isCompleted =
                              controller.isSessionCompleted.value;
                          final isAttending = controller.isAttending.value;

                          debugPrint(
                            '🎯 Attendance Section - isCompleted: $isCompleted, isAttending: $isAttending',
                          );

                          // Show read-only status if: attendance is set (submitted) OR session is completed
                          final showReadOnlyStatus =
                              (isAttending != null) || isCompleted;

                          if (showReadOnlyStatus) {
                            // Show read-only attendance status (for submitted or completed sessions)
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Attendance Status Display
                                Container(
                                  padding: EdgeInsets.all(12.w),
                                  decoration: BoxDecoration(
                                    color: isAttending == true
                                        ? Colors.green[100]
                                        : (isAttending == false
                                              ? Colors.orange[100]
                                              : Colors.grey[100]),
                                    border: Border.all(
                                      color: isAttending == true
                                          ? Colors.green
                                          : (isAttending == false
                                                ? Colors.orange
                                                : Colors.grey),
                                    ),
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        isAttending == true
                                            ? Icons.check_circle
                                            : Icons.cancel,
                                        color: isAttending == true
                                            ? Colors.green
                                            : Colors.orange,
                                        size: 24.r,
                                      ),
                                      SizedBox(width: 12.w),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              isAttending == true
                                                  ? 'You Attended'
                                                  : (isAttending == false
                                                        ? 'You Did Not Attend'
                                                        : 'No Status'),
                                              style: TextStyle(
                                                fontSize: 14.sp,
                                                fontWeight: FontWeight.w600,
                                                color: isAttending == true
                                                    ? Colors.green[800]
                                                    : (isAttending == false
                                                          ? Colors.orange[800]
                                                          : Colors.grey[800]),
                                              ),
                                            ),
                                            if (isAttending == false &&
                                                controller
                                                    .absenceReason
                                                    .value
                                                    .isNotEmpty) ...[
                                              SizedBox(height: 4.h),
                                              Text(
                                                'Reason: ${controller.absenceReason.value}',
                                                style: TextStyle(
                                                  fontSize: 12.sp,
                                                  color: Colors.grey[700],
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          } else {
                            // Show editable attendance toggle for upcoming sessions
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Attendance Toggle
                                Row(
                                  children: [
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () =>
                                            controller.setAttendance(true),
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                            vertical: 12.h,
                                            horizontal: 16.w,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isAttending == true
                                                ? Colors.green
                                                : Colors.grey[300],
                                            borderRadius: BorderRadius.circular(
                                              8.r,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                Icons.check_circle,
                                                color: isAttending == true
                                                    ? Colors.white
                                                    : Colors.grey,
                                                size: 20.r,
                                              ),
                                              SizedBox(width: 2.w),
                                              Text(
                                                'Attending',
                                                style: TextStyle(
                                                  color: isAttending == true
                                                      ? Colors.white
                                                      : Colors.grey,
                                                  fontSize: 12.sp,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 4.w),
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () =>
                                            controller.setAttendance(false),
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                            vertical: 12.h,
                                            horizontal: 16.w,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isAttending == false
                                                ? Colors.orange
                                                : Colors.grey[300],
                                            borderRadius: BorderRadius.circular(
                                              8.r,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                Icons.cancel,
                                                color: isAttending == false
                                                    ? Colors.white
                                                    : Colors.grey,
                                                size: 20.r,
                                              ),
                                              SizedBox(width: 2.w),
                                              Text(
                                                'Not Attending',
                                                style: TextStyle(
                                                  color: isAttending == false
                                                      ? Colors.white
                                                      : Colors.grey,
                                                  fontSize: 12.sp,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            );
                          }
                        }),

                        SizedBox(height: 16.h),

                        // Absence Reason (show only if not attending and upcoming)
                        Obx(() {
                          final isCompleted =
                              controller.isSessionCompleted.value;
                          final isAttending = controller.isAttending.value;

                          // Only show if: user selected "Not Attending" AND session not completed AND attendance not yet submitted
                          if (!isCompleted && isAttending == false) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Reason for Absence',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                TextField(
                                  controller:
                                      controller.absenceReasonController,
                                  maxLines: 3,
                                  decoration: InputDecoration(
                                    hintText: 'Please provide a reason...',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8.r),
                                    ),
                                    contentPadding: EdgeInsets.all(12.w),
                                  ),
                                ),
                                SizedBox(height: 16.h),
                              ],
                            );
                          }
                          return SizedBox.shrink();
                        }),

                        // Submit Button - show while editing, hide after submission
                        Obx(() {
                          final isCompleted =
                              controller.isSessionCompleted.value;
                          final isAttending = controller.isAttending.value;
                          final isAttendanceSubmitted =
                              controller.isAttendanceSubmitted.value;

                          // Show submit only if: attendance is set AND session not completed AND not yet submitted
                          if (isCompleted ||
                              isAttending == null ||
                              isAttendanceSubmitted) {
                            return SizedBox.shrink();
                          }

                          return SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: controller.isLoading.value
                                  ? null
                                  : () => controller.submitAttendance(),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                padding: EdgeInsets.symmetric(vertical: 12.h),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                              ),
                              child: controller.isLoading.value
                                  ? SizedBox(
                                      height: 20.h,
                                      width: 20.h,
                                      child: const CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      'Submit Attendance',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),

              SizedBox(height: 32.h),
            ],
          ),
        );
      }),
    );
  }

  List<Widget> _buildDetailsList(
    Map<String, dynamic> session,
    SessionDetailsController controller,
  ) {
    final details = controller.buildDetailsList(session);
    final widgets = <Widget>[];

    final iconMap = {
      'dateTime': Icons.calendar_today,
      'locationName': Icons.location_on,
      'location': Icons.location_on,
      'competition': Icons.sports,
      'intensity': Icons.flash_on,
      'note': Icons.note,
      'teamId': Icons.group,
      'matchStatus': Icons.info,
      'duration': Icons.timer,
      'coach': Icons.person,
      'sport': Icons.sports_soccer,
    };

    for (var detail in details) {
      if (widgets.isNotEmpty) {
        widgets.add(SizedBox(height: 12.h));
      }

      final icon = iconMap[detail['key']];
      widgets.add(
        Row(
          children: [
            if (icon != null)
              Icon(icon, size: 18.r, color: Colors.grey)
            else
              SizedBox(width: 18.r),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    detail['displayName'],
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[600],
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    detail['displayValue'],
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return widgets;
  }
}
