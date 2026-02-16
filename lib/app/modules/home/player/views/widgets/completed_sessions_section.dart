import 'package:bikelog_strive_app/app/modules/home/player/views/all_sessions_view.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:bikelog_strive_app/app/core/urls/urls.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/services/storage_service/storage_service.dart';

class CompletedSessionsSection extends StatefulWidget {
  const CompletedSessionsSection({super.key});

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
      final teamId = storageService.teamId;
      final playerId = storageService.playerId;

      debugPrint(
        '🔑 Auth Check - Token: ${token != null ? '✅' : '❌'}, TeamId: $teamId, PlayerId: $playerId',
      );

      if (token == null || token.isEmpty) {
        throw Exception('Missing authentication token');
      }
      if (teamId == null || teamId.isEmpty) {
        throw Exception('Missing team ID');
      }
      if (playerId == null || playerId.isEmpty) {
        throw Exception('Missing player ID - Please log in again');
      }

      final response = await _dio.get(
        Urls.getUpcommingCompletedSessions(teamId, playerId),
        options: Options(headers: {'Authorization': token}),
      );

      debugPrint('📥 Completed sessions response: ${response.data}');

      if (response.statusCode == 200) {
        final data = response.data;
        final allSessions = data is Map && data['data'] != null
            ? data['data'] as List
            : (data is List ? data : []);

        debugPrint('📋 Total sessions received: ${allSessions.length}');

        // Filter for completed sessions and extract session data
        final completedList = <dynamic>[];

        for (var item in allSessions) {
          // Check if this is a completed session
          final status = item['status']?.toString().toLowerCase();

          if (status == 'completed') {
            // Extract session details from nested sessionId object
            final sessionData = item['sessionId'];

            if (sessionData != null) {
              // Create a flattened session object with attendance info
              final flattenedSession = {
                '_id': sessionData['_id'] ?? '',
                'type': sessionData['type'] ?? 'Session',
                'datetime': sessionData['datetime'],
                'locationName': sessionData['locationName'] ?? 'TBD',
                'note': sessionData['note'] ?? '',
                'intensity': sessionData['intensity'] ?? 'unknown',
                'durationInMinutes': sessionData['durationInMinutes'] ?? 0,
                // Add attendance information from the parent object
                'isAttending': item['isAttending'],
                'absenceReason': item['absenceReason'],
                'attendanceStatus': item['status'],
              };

              completedList.add(flattenedSession);

              // Set attendance status for UI
              final sessionId = flattenedSession['_id'] as String;
              final isAttending = item['isAttending'];

              if (isAttending == true) {
                attendanceStatus[sessionId] = 'attending';
              } else if (isAttending == false) {
                attendanceStatus[sessionId] = 'not-attending';
                if (item['absenceReason'] != null) {
                  reasonForAbsence[sessionId] = item['absenceReason'];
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
        debugPrint('📊 Attendance status map: $attendanceStatus');
      }
    } catch (e) {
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
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 8.h),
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

  void _showAttendanceDialog(
    BuildContext context,
    String sessionId,
    String sessionType,
  ) {
    String? selectedAttendance; // 'attending' or 'not-attending'
    String? selectedReason;

    final absenceReasons = [
      'Holiday',
      'Exams / Study Commitments',
      'Work Commitments',
      'Illness / Medical',
      'Travel',
      'Other Team Commitments',
      'Others',
    ];

    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        insetPadding: EdgeInsets.symmetric(horizontal: 16.w),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: StatefulBuilder(
          builder: (context, setDialogState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Title
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: AppColors.secondaryColor,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12.r),
                    topRight: Radius.circular(12.r),
                  ),
                ),
                child: Text(
                  'Mark as\nAttendance',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              // Content
              SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(height: 16.h),
                      // Attending button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.yellow[100],
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                          ),
                          onPressed: () {
                            setDialogState(() {
                              selectedAttendance = 'attending';
                              selectedReason = null;
                            });
                          },
                          child: Text(
                            'Attendant',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 10.h),
                      // Not Attending button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                selectedAttendance == 'not-attending'
                                ? Colors.red[100]
                                : Colors.red[50],
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.r),
                              side: BorderSide(
                                color: selectedAttendance == 'not-attending'
                                    ? Colors.red[300]!
                                    : Colors.red[200]!,
                                width: 1,
                              ),
                            ),
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                          ),
                          onPressed: () {
                            setDialogState(() {
                              selectedAttendance = 'not-attending';
                            });
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Not Attendant',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.red[700],
                                ),
                              ),
                              Icon(
                                Icons.arrow_drop_down,
                                color: Colors.red[700],
                                size: 20.r,
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 16.h),
                      // Reason for absence - Show only when not attending
                      if (selectedAttendance == 'not-attending')
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.grey[300]!,
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: EdgeInsets.all(12.w),
                                child: Row(
                                  children: [
                                    Text(
                                      'Reason for Absence:',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey[800],
                                      ),
                                    ),
                                    const Spacer(),
                                    Icon(
                                      Icons.arrow_drop_down,
                                      color: Colors.grey[600],
                                      size: 20.r,
                                    ),
                                  ],
                                ),
                              ),
                              Divider(height: 1, color: Colors.grey[300]),
                              ...absenceReasons.map((reason) {
                                final isSelected = selectedReason == reason;
                                return GestureDetector(
                                  onTap: () {
                                    setDialogState(() {
                                      selectedReason = reason;
                                    });
                                  },
                                  child: Container(
                                    color: isSelected ? Colors.blue[50] : null,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12.w,
                                      vertical: 10.h,
                                    ),
                                    child: Row(
                                      children: [
                                        if (reason != 'Others')
                                          Text(
                                            '• ',
                                            style: TextStyle(
                                              fontSize: 14.sp,
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                        Text(
                                          reason,
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            color: isSelected
                                                ? Colors.blue
                                                : Colors.grey[700],
                                            fontWeight: isSelected
                                                ? FontWeight.w600
                                                : FontWeight.w400,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                              if (selectedReason == 'Others')
                                Padding(
                                  padding: EdgeInsets.all(12.w),
                                  child: TextField(
                                    decoration: InputDecoration(
                                      hintText: 'Enter...',
                                      hintStyle: TextStyle(
                                        fontSize: 12.sp,
                                        color: Colors.grey[400],
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(
                                          4.r,
                                        ),
                                      ),
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: 10.w,
                                        vertical: 8.h,
                                      ),
                                    ),
                                    maxLines: 2,
                                    style: TextStyle(fontSize: 12.sp),
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              // Actions
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.secondaryColor,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                    ),
                    onPressed: selectedAttendance == null
                        ? null
                        : () {
                            _submitAttendance(
                              sessionId,
                              sessionType,
                              selectedAttendance!,
                              selectedReason,
                            );
                            Navigator.pop(dialogContext);
                          },
                    child: Text(
                      'Done',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submitAttendance(
    String sessionId,
    String sessionType,
    String status,
    String? reason,
  ) async {
    try {
      debugPrint('📤 Submitting Attendance:');
      debugPrint('Session ID: $sessionId');
      debugPrint('Status: $status');
      debugPrint('Reason: $reason');

      final token = storageService.authToken;
      if (token == null) {
        throw Exception('Missing authentication token');
      }

      // Prepare request body
      final requestBody = <String, dynamic>{
        'isAttending': status == 'attending',
      };

      // Only add absenceReason if not attending
      if (status == 'not-attending') {
        requestBody['absenceReason'] = reason ?? '';
      }

      debugPrint('📤 Request Body: $requestBody');

      // Determine endpoint based on session type
      final endpoint = sessionType == 'Match'
          ? Urls.submitMatchPlayerResponse(sessionId)
          : Urls.submitPlayerResponse(sessionId);

      final response = await _dio.patch(
        endpoint,
        data: requestBody,
        options: Options(
          headers: {'Authorization': token},
          contentType: 'application/json',
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint('✅ Attendance submitted successfully');

        // Update local state
        setState(() {
          attendanceStatus[sessionId] = status;
          if (status == 'not-attending' && reason != null) {
            reasonForAbsence[sessionId] = reason;
          }
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Attendance marked successfully'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        throw Exception('Failed to submit attendance: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error submitting attendance: $e');

      // Extract error details if it's a DioException
      String errorMessage = 'Failed to submit attendance';
      if (e is DioException) {
        debugPrint('📋 Response Status: ${e.response?.statusCode}');
        debugPrint('📋 Response Data: ${e.response?.data}');
        debugPrint('📋 Response Message: ${e.message}');
        errorMessage =
            e.response?.data.toString() ?? e.message ?? 'Unknown error';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed: $errorMessage'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }
}
