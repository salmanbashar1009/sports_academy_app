import 'package:bikelog_strive_app/app/modules/home/player/views/all_sessions_view.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:bikelog_strive_app/app/core/urls/urls.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/services/storage_service/storage_service.dart';

class CompletedSessionsSection extends StatefulWidget {
  final bool showHeader;
  const CompletedSessionsSection({super.key, this.showHeader = true});

  @override
  State<CompletedSessionsSection> createState() =>
      _CompletedSessionsSectionState();
}

class _CompletedSessionsSectionState extends State<CompletedSessionsSection> {
  // Track attendance status for each session
  final Map<String, String?> attendanceStatus =
      {}; // sessionId -> 'attending'/'not-attending'
  final Map<String, String> reasonForAbsence = {}; // sessionId -> reason text

  // API variables
  late Dio _dio;
  final storageService = StorageService();
  List<dynamic> completedSessions = [];
  bool isLoading = true;
  String? errorMessage;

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
    _fetchCompletedSessions();
  }

  Future<void> _fetchCompletedSessions() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      // Get credentials from storage service
      final token = storageService.authToken;
      final role = storageService.userRole;
      final userId = storageService.userId;
      final playerId = storageService.playerId;

      // Use userId as parentId if role is parent, else fallback to playerId
      final effectiveId = (role == 'parent') ? (userId ?? playerId) : playerId;

      debugPrint(
        '🔑 Completed Sessions - Role: $role, ID: $effectiveId, Token: ${token != null ? '✅' : '❌'}',
      );

      if (token == null || token.isEmpty) {
        throw Exception('Missing authentication token');
      }
      if (effectiveId == null || effectiveId.isEmpty) {
        throw Exception('Missing user ID');
      }

      final response = await _dio.get(
        (role == 'parent')
            ? Urls.getUpcomingCompletedSessions(effectiveId)
            : Urls.getUpcommingCompletedSessions(
                storageService.teamId ?? '',
                effectiveId,
              ),
        options: Options(
          headers: {
            'Authorization': token.startsWith('Bearer')
                ? token
                : 'Bearer $token',
          },
        ),
      );

      debugPrint('📥 Completed sessions response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = response.data;
        List<dynamic> rawSessions;

        if (role == 'parent') {
          rawSessions = data['data'] is List ? data['data'] : [];
        } else {
          rawSessions = data is Map && data['data'] != null
              ? data['data'] as List
              : (data is List ? data : []);
        }

        debugPrint('📋 Total sessions received: ${rawSessions.length}');

        // Filter for completed sessions and extract session data
        final completedList = <dynamic>[];

        for (var item in rawSessions) {
          final status = item['status']?.toString().toLowerCase();

          if (status == 'completed') {
            if (role == 'parent') {
              // Parent structure: session is the top-level object
              completedList.add(item);

              // Extract attendance for the UI mapping (first child for preview)
              final sessionId = item['_id'] ?? item['id'] ?? '';
              final attendanceList = item['attendance'];
              if (attendanceList is List && attendanceList.isNotEmpty) {
                final record = attendanceList.first;
                final isAttending = record['isAttending'];
                if (isAttending == true) {
                  attendanceStatus[sessionId] = 'attending';
                } else if (isAttending == false) {
                  attendanceStatus[sessionId] = 'not-attending';
                  reasonForAbsence[sessionId] =
                      record['absenceReason']?.toString() ??
                      'No reason provided';
                }
              }
            } else {
              // Player structure: details are inside 'sessionId'
              final sessionData = item['sessionId'];
              if (sessionData != null) {
                final flattenedSession = {
                  '_id': sessionData['_id'] ?? '',
                  'type': sessionData['type'] ?? 'Session',
                  'datetime': sessionData['datetime'],
                  'locationName': sessionData['locationName'] ?? 'TBD',
                  'note': sessionData['note'] ?? '',
                  'intensity': sessionData['intensity'] ?? 'unknown',
                  'durationInMinutes': sessionData['durationInMinutes'] ?? 0,
                  'isAttending': item['isAttending'],
                  'absenceReason': item['absenceReason'],
                  'attendanceStatus': item['status'],
                  'attendance': [
                    {
                      'isAttending': item['isAttending'],
                      'absenceReason': item['absenceReason'],
                    },
                  ],
                };
                completedList.add(flattenedSession);

                final sessionId = flattenedSession['_id'] as String;
                final isAttending = item['isAttending'];
                if (isAttending == true) {
                  attendanceStatus[sessionId] = 'attending';
                } else if (isAttending == false) {
                  attendanceStatus[sessionId] = 'not-attending';
                  reasonForAbsence[sessionId] = item['absenceReason'] ?? '';
                }
              }
            }
          }
        }

        setState(() {
          completedSessions = completedList;
          isLoading = false;
        });

        debugPrint('✅ Fetched ${completedSessions.length} completed sessions');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = 'Failed to load sessions: ${e.toString()}';
        isLoading = false;
        completedSessions = [];
      });
      debugPrint('❌ Error fetching completed sessions: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      color: AppColors.primaryColor,
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.only(top: 12.h),
        child: Column(
          children: [
            /// Completed sessions header
            if (widget.showHeader)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                child: Row(
                  children: [
                    Row(
                      children: [
                        Text(
                          '✅ ',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontSize: 35.sp,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        Text(
                          'Completed\nSessions',
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            if (widget.showHeader) SizedBox(height: 8.h),
            // Show loading or error state
            if (isLoading)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 24.h),
                child: CircularProgressIndicator(
                  color: AppColors.secondaryColor,
                ),
              )
            else if (errorMessage != null)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 24.h, horizontal: 16.w),
                child: Text(
                  errorMessage!,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.sp, color: Colors.red),
                ),
              )
            else if (completedSessions.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 24.h),
                child: Text(
                  'No completed sessions',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                ),
              )
            else
              // Display completed sessions from API
              Column(
                children: [
                  ...completedSessions.take(3).map((session) {
                    final sessionId = session['_id'] ?? session['id'] ?? '';
                    final status = attendanceStatus[sessionId];
                    final sessionType = session['type'] ?? 'Session';
                    final dateTime = session['datetime'] != null
                        ? DateTime.parse(session['datetime'])
                        : DateTime.now();
                    final location = session['locationName'] ?? 'TBD';
                    final description = session['note'] ?? '';
                    final intensity = session['intensity'] ?? 'unknown';
                    final duration = session['durationInMinutes'] ?? 0;
                    final attendance = session['attendance'] ?? [];

                    return Container(
                      margin: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 8.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(color: Colors.grey[300]!, width: 1),
                      ),
                      child: GestureDetector(
                        onTap: () {
                          Get.toNamed(
                            '/session-page',
                            arguments: {
                              'sessionId': sessionId,
                              'sessionType': sessionType,
                              'isPlayerView': true,
                            },
                          );
                        },
                        child: Padding(
                          padding: EdgeInsets.all(12.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8.w,
                                      vertical: 4.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.green[100],
                                      borderRadius: BorderRadius.circular(4.r),
                                    ),
                                    child: Text(
                                      sessionType,
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.green[700],
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    '📅 ${dateTime.toString().split(' ')[0]}',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8.h),
                              if (storageService.userRole == 'parent' &&
                                  attendance is List &&
                                  attendance.isNotEmpty)
                                Padding(
                                  padding: EdgeInsets.only(bottom: 8.h),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.people_outline,
                                        size: 14.sp,
                                        color: Colors.grey[600],
                                      ),
                                      SizedBox(width: 4.w),
                                      Expanded(
                                        child: Text(
                                          'For: ${attendance.map((e) => (e['player'] != null) ? "${e['player']['firstName'] ?? ''} ${e['player']['lastName'] ?? ''}".trim() : "Child").join(", ")}',
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.grey[700],
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              if (description.isNotEmpty)
                                Text(
                                  description,
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              SizedBox(height: 6.h),
                              Text(
                                '📍 $location',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: Colors.grey[600],
                                ),
                              ),
                              SizedBox(height: 6.h),
                              Row(
                                children: [
                                  Text(
                                    '⏱️ ${duration}min',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Text(
                                    '💪 ${intensity[0].toUpperCase()}${intensity.substring(1)}',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 12.h),
                              // ATTENDANCE SECTION
                              Divider(height: 1, color: Colors.grey[300]),
                              SizedBox(height: 10.h),
                              if (status == null)
                                // No status set - Show View button
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              AppColors.secondaryColor,
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              6.r,
                                            ),
                                          ),
                                          padding: EdgeInsets.symmetric(
                                            vertical: 8.h,
                                            horizontal: 12.w,
                                          ),
                                        ),
                                        onPressed: () {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text('View coming soon'),
                                            ),
                                          );
                                        },
                                        icon: Icon(
                                          Icons.visibility,
                                          size: 16.sp,
                                          color: AppColors.primaryColor,
                                        ),
                                        label: Text(
                                          'View',
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            color: AppColors.primaryColor,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              else if (status == 'attending')
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.blue,
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              6.r,
                                            ),
                                          ),
                                          padding: EdgeInsets.symmetric(
                                            vertical: 8.h,
                                          ),
                                        ),
                                        onPressed: () {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text('View coming soon'),
                                            ),
                                          );
                                        },
                                        icon: Icon(
                                          Icons.visibility,
                                          size: 16.sp,
                                        ),
                                        label: Text(
                                          'View',
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 8.w),
                                    Expanded(
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 12.w,
                                          vertical: 8.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.green[50],
                                          borderRadius: BorderRadius.circular(
                                            6.r,
                                          ),
                                          border: Border.all(
                                            color: Colors.green[300]!,
                                            width: 1,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.check_circle,
                                              color: Colors.green,
                                              size: 16.r,
                                            ),
                                            SizedBox(width: 6.w),
                                            Expanded(
                                              child: Text(
                                                'Attending',
                                                style: TextStyle(
                                                  fontSize: 12.sp,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.green[700],
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              else if (status == 'not-attending')
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.blue,
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              6.r,
                                            ),
                                          ),
                                          padding: EdgeInsets.symmetric(
                                            vertical: 8.h,
                                          ),
                                        ),
                                        onPressed: () {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text('View coming soon'),
                                            ),
                                          );
                                        },
                                        icon: Icon(
                                          Icons.visibility,
                                          size: 16.sp,
                                        ),
                                        label: Text(
                                          'View',
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 8.w),
                                    Expanded(
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 10.w,
                                          vertical: 8.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.red,
                                          borderRadius: BorderRadius.circular(
                                            6.r,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.cancel,
                                              color: Colors.white,
                                              size: 16.r,
                                            ),
                                            SizedBox(width: 6.w),
                                            Expanded(
                                              child: Text(
                                                'Not Attending',
                                                style: TextStyle(
                                                  fontSize: 12.sp,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.white,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                  if (completedSessions.length > 3)
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 12.h,
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.r),
                              side: BorderSide(
                                color: AppColors.secondaryColor,
                                width: 1.5,
                              ),
                            ),
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AllSessionsView(
                                  sessionType: 'completed',
                                ),
                              ),
                            );
                          },
                          child: Text(
                            'View all ',
                            style: TextStyle(
                              color: AppColors.secondaryColor,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  // Track dialog state
  final Map<String, String?> dialogSelectedReason =
      {}; // sessionId -> selected reason
}
