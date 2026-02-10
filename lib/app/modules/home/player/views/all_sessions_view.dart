import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/services/storage_service/storage_service.dart';
import 'package:bikelog_strive_app/app/core/urls/urls.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart' hide Response, FormData, MultipartFile;

class AllSessionsView extends StatefulWidget {
  final String sessionType; // 'upcoming' or 'completed'

  const AllSessionsView({super.key, required this.sessionType});

  @override
  State<AllSessionsView> createState() => _AllSessionsViewState();
}

class _AllSessionsViewState extends State<AllSessionsView> {
  // Track attendance status for each session
  final Map<String, String?> attendanceStatus =
      {}; // sessionId -> 'attending'/'not-attending'
  final Map<String, String> reasonForAbsence = {}; // sessionId -> reason text
  final Map<String, String?> dialogSelectedReason = {};

  // API variables
  late Dio _dio;
  final storageService = StorageService();
  List<dynamic> sessions = [];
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
    _fetchSessions();
  }

  Future<void> _fetchSessions() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      // Get credentials
      final token = storageService.authToken;
      final teamId = storageService.teamId;
      final playerId = storageService.playerId;

      if (token == null || token.isEmpty) {
        throw Exception('Missing authentication token');
      }
      if (teamId == null || teamId.isEmpty) throw Exception('Missing team ID');
      if (playerId == null || playerId.isEmpty) {
        throw Exception('Missing player ID');
      }

      // Use the new player-specific API endpoint
      final response = await _safeGet(
        Urls.getUpcommingCompletedSessions(teamId, playerId),
        token,
      );

      debugPrint('🔍 API Response received: ${response != null}');

      final allSessions = <dynamic>[];

      if (response != null) {
        final data = response.data;
        debugPrint('🔍 Response data type: ${data.runtimeType}');
        debugPrint('🔍 Response data: $data');

        final list = data is List ? data : data['data'] ?? [];
        if (list is List) {
          allSessions.addAll(list);
          debugPrint(
            '✅ Extracted ${list.length} sessions from getUpcommingCompletedSessions',
          );
        }
      } else {
        debugPrint('❌ Response is null');
      }

      debugPrint('🔍 Total sessions before filtering: ${allSessions.length}');
      debugPrint('🔍 Looking for sessionType: ${widget.sessionType}');

      final filteredSessions = <dynamic>[];

      for (var session in allSessions) {
        // Filter based on status field from API
        final status = session['status']?.toString().toLowerCase() ?? '';
        debugPrint(
          '🔍 Session status: "$status" (sessionType: ${widget.sessionType})',
        );

        // For completed sessions, only show sessions with status "completed"
        // For upcoming sessions, show sessions that are NOT completed
        final matchesRequest = widget.sessionType == 'completed'
            ? status == 'completed'
            : status != 'completed';

        debugPrint('🔍 Matches request: $matchesRequest');

        if (matchesRequest) {
          filteredSessions.add(session);

          // Extract attendance status
          final sessionId = session['_id'] ?? session['id'] ?? '';
          if (sessionId.isNotEmpty) {
            final attendanceList = session['attendance'];
            if (attendanceList is List) {
              dynamic currentPlayerAttendance;
              for (var record in attendanceList) {
                if (record is Map) {
                  final recordPlayerId =
                      record['player']?['_id'] ?? record['playerId'];
                  if (recordPlayerId == playerId) {
                    currentPlayerAttendance = record;
                    break;
                  }
                }
              }

              if (currentPlayerAttendance != null) {
                final isAttending = currentPlayerAttendance['isAttending'];
                final absenceReason = currentPlayerAttendance['absenceReason'];
                if (isAttending == true) {
                  attendanceStatus[sessionId] = 'attending';
                } else if (isAttending == false) {
                  attendanceStatus[sessionId] = 'not-attending';
                  if (absenceReason != null) {
                    reasonForAbsence[sessionId] = absenceReason;
                  }
                }
              }
            }
          }
        }
      }

      // Sort sessions by datetime
      if (widget.sessionType == 'upcoming') {
        filteredSessions.sort((a, b) {
          final dateA = DateTime.parse(
            a['datetime'] ?? DateTime.now().toIso8601String(),
          );
          final dateB = DateTime.parse(
            b['datetime'] ?? DateTime.now().toIso8601String(),
          );
          return dateA.compareTo(dateB);
        });
      } else {
        filteredSessions.sort((a, b) {
          final dateA = DateTime.parse(
            a['datetime'] ?? DateTime.now().toIso8601String(),
          );
          final dateB = DateTime.parse(
            b['datetime'] ?? DateTime.now().toIso8601String(),
          );
          return dateB.compareTo(dateA);
        });
      }

      debugPrint('✅ Final filtered sessions count: ${filteredSessions.length}');

      setState(() {
        sessions = filteredSessions;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = 'Failed to load sessions: $e';
        isLoading = false;
        sessions = [];
      });
      debugPrint('❌ Error fetching sessions: $e');
    }
  }

  Future<void> _submitAttendance(
    String sessionId,
    String sessionType,
    String status,
    String? reason,
  ) async {
    try {
      final token = storageService.authToken;
      if (token == null) throw Exception('Missing authentication token');

      final requestBody = <String, dynamic>{
        'isAttending': status == 'attending',
      };
      if (status == 'not-attending') {
        requestBody['absenceReason'] = reason ?? '';
      }

      final isMatch = sessionType.toLowerCase().contains('match');
      final endpoint = isMatch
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
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _deleteSession(String sessionId, String sessionType) async {
    try {
      final token = storageService.authToken;
      if (token == null) return;

      final isMatch = sessionType.toLowerCase().contains('match');
      final endpoint = isMatch
          ? Urls.deleteMatchSession(sessionId)
          : Urls.deleteSession(sessionId);

      final response = await _dio.delete(
        endpoint,
        options: Options(headers: {'Authorization': token}),
      );

      if (response.statusCode == 200) {
        setState(() {
          sessions.removeWhere((s) {
            final id = s['_id'] ?? s['id'];
            return id == sessionId;
          });
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Session cancelled successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to cancel: $e')));
    }
  }

  void _showAttendanceDialog(
    BuildContext context,
    String sessionId,
    String sessionType,
  ) {
    String? selectedAttendance;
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
              SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(height: 16.h),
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
                            children: [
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
                                    onChanged: (val) => selectedReason = val,
                                    decoration: InputDecoration(
                                      hintText: 'Enter reason...',
                                      border: OutlineInputBorder(),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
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

  void _showCancelSessionDialog(
    BuildContext context,
    String sessionId,
    String sessionType,
    dynamic session,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Cancel Session'),
          content: Text(
            'Are you sure you want to cancel this ${session['type']} session?',
          ),
          actions: [
            TextButton(
              child: const Text('No'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text('Yes', style: TextStyle(color: Colors.red)),
              onPressed: () {
                Navigator.of(context).pop();
                _deleteSession(sessionId, sessionType);
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.sessionType == 'upcoming'
              ? 'Upcoming Sessions'
              : 'Completed Sessions',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            fontFamily: 'Poppins',
          ),
        ),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : errorMessage != null
          ? Center(
              child: Text(errorMessage!, style: TextStyle(color: Colors.red)),
            )
          : sessions.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.event_busy, size: 64.r, color: Colors.grey[300]),
                  SizedBox(height: 16.h),
                  Text(
                    widget.sessionType == 'upcoming'
                        ? 'No upcoming sessions'
                        : 'No completed sessions',
                    style: TextStyle(color: Colors.grey, fontSize: 16.sp),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: EdgeInsets.all(16.w),
              itemCount: sessions.length,
              itemBuilder: (context, index) {
                final session = sessions[index];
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

                return GestureDetector(
                  onLongPress: () {
                    // Only allow cancelling upcoming sessions
                    if (widget.sessionType == 'upcoming') {
                      _showCancelSessionDialog(
                        context,
                        sessionId,
                        sessionType,
                        session,
                      );
                    }
                  },
                  child: Container(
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
                                      icon: Icon(Icons.visibility, size: 16.sp),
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
                                      icon: Icon(Icons.visibility, size: 16.sp),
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
                  ),
                );
              },
            ),
    );
  }

  Future<Response?> _safeGet(String url, String token) async {
    try {
      debugPrint('🚀 Requesting: $url');
      final response = await _dio.get(
        url,
        options: Options(headers: {'Authorization': token}),
      );
      return response;
    } catch (e) {
      debugPrint('❌ Error fetching $url: $e');
      return null;
    }
  }
}
