import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart';
import 'package:bikelog_strive_app/app/core/urls/urls.dart';
import 'package:bikelog_strive_app/app/core/services/storage_service/storage_service.dart';
import 'package:bikelog_strive_app/app/modules/home/player/controllers/player_controller.dart';

class MatchInvitationsSection extends StatefulWidget {
  const MatchInvitationsSection({super.key});

  @override
  State<MatchInvitationsSection> createState() =>
      _MatchInvitationsSectionState();
}

class _MatchInvitationsSectionState extends State<MatchInvitationsSection> {
  late Dio _dio;
  final storageService = StorageService();
  final Map<String, String> attendanceStatus =
      {}; // sessionId -> 'attending'/'not-attending'

  @override
  void initState() {
    super.initState();
    _dio = Dio(
      BaseOptions(
        baseUrl: Urls.baseUrl,
        connectTimeout: const Duration(seconds: 90),
        receiveTimeout: const Duration(seconds: 90),
      ),
    );
  }

  void _showAttendanceDialog(
    BuildContext context,
    String sessionId,
    String opponent,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Match Attendance'),
          content: Text('Will you attend the match against $opponent?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _updateAttendance(sessionId, 'not-attending');
              },
              child: const Text(
                'Not Attending',
                style: TextStyle(color: Colors.red),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _updateAttendance(sessionId, 'attending');
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text(
                'Attending',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _updateAttendance(String sessionId, String status) async {
    try {
      final token = storageService.authToken;
      final playerId = storageService.playerId;

      if (token == null || playerId == null) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Authorization failed')));
        }
        return;
      }

      debugPrint('📤 Updating match attendance: $sessionId -> $status');

      final response = await _dio.post(
        '/matchSession/$sessionId/attendance',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
        data: {'playerId': playerId, 'status': status},
      );

      debugPrint('📥 Attendance Update Response: $response');

      if (!mounted) return;

      setState(() {
        attendanceStatus[sessionId] = status;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            status == 'attending'
                ? '✅ You are attending this match'
                : '❌ You are not attending this match',
          ),
          backgroundColor: status == 'attending' ? Colors.green : Colors.orange,
        ),
      );

      // Refresh sessions
      if (Get.isRegistered<PlayerController>()) {
        await Get.find<PlayerController>().fetchAllSessions();
      }
    } catch (e) {
      debugPrint('❌ Error updating attendance: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PlayerController>(
      builder: (controller) {
        // Filter only match sessions (upcoming)
        final matchSessions = controller.upcomingSessions
            .where(
              (session) =>
                  session.type.toLowerCase().contains('match') &&
                  session.dateTime.isAfter(DateTime.now()),
            )
            .toList();

        if (matchSessions.isEmpty) {
          return const SizedBox.shrink();
        }

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '⚽ Match Sessions',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 12.h),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: matchSessions.length > 3 ? 3 : matchSessions.length,
                itemBuilder: (context, index) {
                  final session = matchSessions[index];
                  final status = attendanceStatus[session.id] ?? '';
                  final isAttending = status == 'attending';
                  final isNotAttending = status == 'not-attending';

                  return Container(
                    margin: EdgeInsets.only(bottom: 12.h),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: Colors.grey.shade200, width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8.r,
                          offset: Offset(0, 2.h),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(12.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header: Match badge with opponent and date
                          Row(
                            children: [
                              // Match badge
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8.w,
                                  vertical: 4.h,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade100,
                                  borderRadius: BorderRadius.circular(6.r),
                                ),
                                child: Text(
                                  'match',
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    color: Colors.red.shade700,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              // Date
                              Text(
                                session.dateTime.toString().split(' ')[0],
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 10.h),

                          // Opponent
                          Text(
                            'vs ${session.opponent}',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 6.h),

                          // Location
                          Row(
                            children: [
                              Icon(
                                Icons.location_on,
                                size: 14.sp,
                                color: Colors.grey.shade600,
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                session.location,
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color: Colors.grey.shade600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),

                          if (session.description.isNotEmpty)
                            Padding(
                              padding: EdgeInsets.only(top: 8.h),
                              child: Text(
                                session.description,
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color: Colors.grey.shade700,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),

                          SizedBox(height: 12.h),

                          // Attendance Status Badge
                          if (isAttending)
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 8.h,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.green.shade50,
                                border: Border.all(
                                  color: Colors.green.shade300,
                                ),
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.check_circle,
                                        size: 18.sp,
                                        color: Colors.green.shade600,
                                      ),
                                      SizedBox(width: 8.w),
                                      Text(
                                        'Attending',
                                        style: TextStyle(
                                          fontSize: 13.sp,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.green.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  GestureDetector(
                                    onTap: () => _showAttendanceDialog(
                                      context,
                                      session.id,
                                      session.opponent ?? 'Match',
                                    ),
                                    child: Text(
                                      'Change',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: Colors.blue.shade600,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else if (isNotAttending)
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 8.h,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.orange.shade50,
                                border: Border.all(
                                  color: Colors.orange.shade300,
                                ),
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.cancel,
                                        size: 18.sp,
                                        color: Colors.orange.shade600,
                                      ),
                                      SizedBox(width: 8.w),
                                      Text(
                                        'Not Attending',
                                        style: TextStyle(
                                          fontSize: 13.sp,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.orange.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  GestureDetector(
                                    onTap: () => _showAttendanceDialog(
                                      context,
                                      session.id,
                                      session.opponent ?? 'Match',
                                    ),
                                    child: Text(
                                      'Change',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: Colors.blue.shade600,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            // No status selected yet
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 8.h,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                border: Border.all(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.help_outline,
                                        size: 18.sp,
                                        color: Colors.grey.shade600,
                                      ),
                                      SizedBox(width: 8.w),
                                      Text(
                                        'Pending Response',
                                        style: TextStyle(
                                          fontSize: 13.sp,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  GestureDetector(
                                    onTap: () => _showAttendanceDialog(
                                      context,
                                      session.id,
                                      session.opponent ?? 'Match',
                                    ),
                                    child: Text(
                                      'Respond',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: Colors.blue.shade600,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          SizedBox(height: 12.h),

                          // View button
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                // Navigate to match details if needed
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green.shade50,
                                foregroundColor: Colors.green.shade600,
                                elevation: 0,
                                side: BorderSide(color: Colors.green.shade200),
                              ),
                              child: const Text('View'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
