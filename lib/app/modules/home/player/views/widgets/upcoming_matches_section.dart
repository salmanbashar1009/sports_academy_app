import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/session_card_header.dart';
import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/services/storage_service/storage_service.dart';
import '../../../../../core/urls/urls.dart';
import '../../../../../routes/app_pages.dart';

/// ============================= ///

class UpcomingMatchesSection extends StatefulWidget {
  const UpcomingMatchesSection({super.key});

  @override
  State<UpcomingMatchesSection> createState() => _UpcomingMatchesSectionState();
}

class _UpcomingMatchesSectionState extends State<UpcomingMatchesSection> {
  // Track attendance status for each session
  final Map<String, String?> attendanceStatus =
      {}; // sessionId -> 'attending'/'not-attending'/null
  final Map<String, String> reasonForAbsence = {}; // sessionId -> reason text

  // API variables
  late dio.Dio _dio;
  final storageService = StorageService();
  List<dynamic> upcomingMatches = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _dio = dio.Dio(
      dio.BaseOptions(
        baseUrl: Urls.baseUrl,
        connectTimeout: const Duration(seconds: 90),
        receiveTimeout: const Duration(seconds: 90),
      ),
    );
    _fetchUpcomingMatches();
  }

  String _normalizeId(dynamic value) {
    if (value == null) return '';
    String str = value.toString().trim();

    // Handle MongoDB ObjectId string format: ObjectId("...") or ObjectId('...')
    if (str.startsWith("ObjectId(") || str.startsWith("ObjectId('")) {
      final start = str.indexOf('"') + 1 > 0
          ? str.indexOf('"') + 1
          : str.indexOf("'") + 1;
      final end = str.lastIndexOf('"') > 0
          ? str.lastIndexOf('"')
          : str.lastIndexOf("'");
      if (start > 0 && end > start) {
        return str.substring(start, end);
      }
    }
    return str;
  }

  Future<void> _fetchUpcomingMatches() async {
    try {
      if (!mounted) return;
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      final token = storageService.authToken;
      final teamId = storageService.teamId;
      final playerId = storageService.playerId;
      final role = storageService.userRole;
      final userId = storageService.userId;

      if (token == null || token.isEmpty)
        throw Exception('Missing authentication token');

      final normalizedPlayerId = playerId?.toString().trim();

      attendanceStatus.clear();
      reasonForAbsence.clear();

      final effectiveUserId = (role == 'parent') ? (userId ?? playerId) : null;

      debugPrint(
        '🔍 _fetchUpcomingMatches: role=$role, teamId=$teamId, effectiveUserId=$effectiveUserId',
      );

      dio.Response response;

      if (role == 'parent' && effectiveUserId != null) {
        debugPrint(
          '📡 Calling Parent Matches API: ${Urls.getUpcomingMatches(effectiveUserId)}',
        );
        response = await _dio.get(
          Urls.getUpcomingMatches(effectiveUserId),
          options: dio.Options(
            headers: {
              'Authorization': token.startsWith('Bearer')
                  ? token
                  : 'Bearer $token',
            },
          ),
        );
      } else {
        if (teamId == null || teamId.isEmpty)
          throw Exception('Missing team ID');
        debugPrint(
          '📡 Calling Team Matches API: ${Urls.getTeamMatchSessions(teamId)}',
        );
        response = await _dio.get(
          Urls.getTeamMatchSessions(teamId),
          options: dio.Options(
            headers: {
              'Authorization': token.startsWith('Bearer')
                  ? token
                  : 'Bearer $token',
            },
          ),
        );
      }

      debugPrint('📥 Response Status: ${response.statusCode}');
      if (response.statusCode == 200) {
        final data = response.data;
        if (role == 'parent') {
          debugPrint('📥 Parent API Response: $data');
        }

        List<dynamic> allMatches = [];

        if (role == 'parent') {
          // Parent API structure: data['data']['data']
          final innerData = data is Map ? data['data'] : null;
          if (innerData is Map && innerData['data'] is List) {
            allMatches = innerData['data'];
          } else if (data is Map && data['data'] is List) {
            // Fallback if structure is slightly different
            allMatches = data['data'];
          }
        } else {
          allMatches = data is List
              ? data
              : (data is Map ? (data['data'] ?? []) : []);
        }

        debugPrint('📊 Processing ${allMatches.length} matches');

        final now = DateTime.now();
        final startOfToday = DateTime(now.year, now.month, now.day);
        final matches = <dynamic>[];

        for (var session in allMatches) {
          if (session is! Map) {
            debugPrint('⚠️ Skipping invalid match session: $session');
            continue;
          }

          DateTime dateTime;
          try {
            dateTime = DateTime.parse(session['datetime']?.toString() ?? '');
          } catch (e) {
            dateTime = DateTime.now();
          }

          // Show matches from the last 2 days to include recent ones (for parents/testing)
          final windowStart = (role == 'parent')
              ? now.subtract(const Duration(days: 2))
              : startOfToday;

          if (dateTime.isAfter(windowStart)) {
            matches.add(session);

            final sessionIdRaw = session['_id'] ?? session['id'] ?? '';
            final sessionId = _normalizeId(sessionIdRaw);

            if (sessionId.isNotEmpty) {
              if (role == 'parent') {
                // Restore parent-view attendance from 'players' array
                final playersList = session['players'];
                if (playersList is List && playersList.isNotEmpty) {
                  // For now, we look for the first child's attendance
                  // This will be refined to show all children in a future update
                  final record = playersList.first;
                  final isAttending = record['isAttending'];
                  if (isAttending == true) {
                    attendanceStatus[sessionId] = 'attending';
                  } else if (isAttending == false) {
                    attendanceStatus[sessionId] = 'not-attending';
                    final reason = record['absenceReason']?.toString().trim();
                    if (reason != null && reason.isNotEmpty) {
                      reasonForAbsence[sessionId] = reason;
                    }
                  }
                }
              } else {
                // Player-view attendance from 'attendance' list
                final attendanceList = session['attendance'];
                if (attendanceList is List) {
                  for (var record in attendanceList) {
                    if (record is! Map) continue;

                    String? recordPlayerId;
                    final playerIdField =
                        record['playerId'] ??
                        record['player_id'] ??
                        record['player'];

                    if (playerIdField is String) {
                      recordPlayerId = playerIdField.trim();
                    } else if (playerIdField is Map) {
                      recordPlayerId =
                          (playerIdField['_id'] ?? playerIdField['id'])
                              ?.toString()
                              .trim();
                    }

                    if (recordPlayerId == normalizedPlayerId) {
                      final isAttending = record['isAttending'];
                      if (isAttending == true) {
                        attendanceStatus[sessionId] = 'attending';
                      } else if (isAttending == false) {
                        attendanceStatus[sessionId] = 'not-attending';
                        final reason = record['absenceReason']
                            ?.toString()
                            .trim();
                        if (reason != null && reason.isNotEmpty) {
                          reasonForAbsence[sessionId] = reason;
                        }
                      }
                      break;
                    }
                  }
                }
              }
            }
          }
        }

        if (!mounted) return;
        setState(() {
          upcomingMatches = matches;

          // Only show dummy data if the API returns absolutely nothing
          if (upcomingMatches.isEmpty && allMatches.isEmpty) {
            upcomingMatches = [
              {
                '_id': 'dummy_1',
                'type': 'Match',
                'datetime': DateTime.now()
                    .add(const Duration(days: 1))
                    .toIso8601String(),
                'locationName': 'National Stadium',
                'opponentTeamName': 'Thunder Wolves',
                'note': 'Championship Final - Be there 1 hour early.',
                'intensity': 'High',
                'durationInMinutes': 90,
                'attendance': [],
              },
            ];
          }

          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('❌ Error fetching matches: $e');
      if (!mounted) return;

      setState(() {
        upcomingMatches = [
          {
            '_id': 'dummy_1',
            'type': 'Match',
            'datetime': DateTime.now()
                .add(const Duration(days: 1))
                .toIso8601String(),
            'locationName': 'National Stadium',
            'opponentTeamName': 'Thunder Wolves',
            'note': 'Championship Final - Be there 1 hour early.',
            'intensity': 'High',
            'durationInMinutes': 90,
            'attendance': [],
          },
        ];
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!isLoading && upcomingMatches.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      color: AppColors.primaryColor,
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.only(top: 12.h),
        child: Column(
          children: [
            SessionCardHeader(
              title: 'Upcoming\nMatches ',
              emoji: '🏆 ',
              subtitle: 'Scheduled matches',
            ),
            SizedBox(height: 8.h),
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
            else
              Column(
                children: [
                  ...upcomingMatches.take(3).map((session) {
                    final sessionIdRaw = session['_id'] ?? session['id'] ?? '';
                    final sessionId = _normalizeId(sessionIdRaw);
                    final status = attendanceStatus[sessionId];

                    final sessionType = session['type'] ?? 'Match';

                    DateTime dateTime;
                    try {
                      dateTime = DateTime.parse(session['datetime'] ?? '');
                    } catch (_) {
                      dateTime = DateTime.now();
                    }

                    final location = session['locationName'] ?? 'TBD';
                    final description = session['note'] ?? '';
                    final opponent = session['opponentTeamName'] ?? '';

                    final rawIntensity = (session['intensity'] ?? 'unknown')
                        .toString()
                        .trim()
                        .toLowerCase();
                    final intensity = rawIntensity.isNotEmpty
                        ? rawIntensity[0].toUpperCase() +
                              rawIntensity.substring(1)
                        : 'Unknown';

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
                                    color: Colors.red[100],
                                    borderRadius: BorderRadius.circular(4.r),
                                  ),
                                  child: Text(
                                    sessionType,
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.red[700],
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
                            if (opponent.isNotEmpty)
                              Padding(
                                padding: EdgeInsets.only(bottom: 4.h),
                                child: Text(
                                  'Vs $opponent',
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.secondaryColor,
                                  ),
                                ),
                              ),

                            // If parent, show which child(ren) this match is for
                            if (storageService.userRole == 'parent')
                              Padding(
                                padding: EdgeInsets.only(bottom: 8.h),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.child_care,
                                      size: 14.sp,
                                      color: Colors.blue[700],
                                    ),
                                    SizedBox(width: 4.w),
                                    Expanded(
                                      child: Text(
                                        () {
                                          final players = session['players'];
                                          if (players is List &&
                                              players.isNotEmpty) {
                                            final names = players
                                                .map((p) {
                                                  final pi = p['player'];
                                                  if (pi is Map) {
                                                    return '${pi['firstName'] ?? ''} ${pi['lastName'] ?? ''}'
                                                        .trim();
                                                  }
                                                  return 'Child';
                                                })
                                                .join(', ');
                                            return 'For: $names';
                                          }
                                          return 'For: My Children';
                                        }(),
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.blue[700],
                                        ),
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
                                  '💪 $intensity',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 12.h),
                            Divider(height: 1, color: Colors.grey[300]),
                            SizedBox(height: 10.h),

                            // Attendance buttons - always show if status is null or unknown
                            if (status == null)
                              Row(
                                children: [
                                  SizedBox(
                                    width: 100.w,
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
                                        // ScaffoldMessenger.of(context).showSnackBar(
                                        //   const SnackBar(content: Text('View coming soon')),
                                        // );
                                        Get.toNamed(
                                          Routes.UPCOMING_MATCH_VIEW,
                                          arguments: {'matchId': sessionId},
                                        );
                                      },
                                      icon: Icon(
                                        Icons.visibility,
                                        color: Colors.white,
                                        size: 16.sp,
                                      ),
                                      label: Text(
                                        'View',
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  Expanded(
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.amber[100],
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
                                        _showAttendanceDialog(
                                          context,
                                          sessionId,
                                        );
                                      },
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'Mark Attendance',
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.grey[800],
                                            ),
                                          ),
                                          Icon(
                                            Icons.arrow_drop_down,
                                            color: Colors.grey[800],
                                            size: 18.r,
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
                                        color: Colors.white,
                                      ),
                                      label: Text(
                                        'View',
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () => _showAttendanceDialog(
                                        context,
                                        sessionId,
                                      ),
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 10.w,
                                          vertical: 8.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.orange[50],
                                          borderRadius: BorderRadius.circular(
                                            6.r,
                                          ),
                                          border: Border.all(
                                            color: Colors.orange[300]!,
                                            width: 1,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.cancel,
                                              color: Colors.orange[700],
                                              size: 16.r,
                                            ),
                                            SizedBox(width: 6.w),
                                            Expanded(
                                              child: Text(
                                                'Not Attending',
                                                style: TextStyle(
                                                  fontSize: 12.sp,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.orange[700],
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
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
                                        color: Colors.white,
                                      ),
                                      label: Text(
                                        'View',
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () => _showAttendanceDialog(
                                        context,
                                        sessionId,
                                      ),
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 10.w,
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
                                            Text(
                                              'Attending',
                                              style: TextStyle(
                                                fontSize: 12.sp,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.green[700],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            else
                              // Fallback - show buttons even if status is unexpected value
                              Row(
                                children: [
                                  SizedBox(
                                    width: 100.w,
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
                                        color: Colors.white,
                                        size: 16.sp,
                                      ),
                                      label: Text(
                                        'View',
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  Expanded(
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.amber[100],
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
                                        _showAttendanceDialog(
                                          context,
                                          sessionId,
                                        );
                                      },
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'Mark Attendance (?)',
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.grey[800],
                                            ),
                                          ),
                                          Icon(
                                            Icons.arrow_drop_down,
                                            color: Colors.grey[800],
                                            size: 18.r,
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
                    );
                  }),
                ],
              ),
          ],
        ),
      ),
    );
  }

  void _showAttendanceDialog(BuildContext context, String sessionId) {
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
                                ? Colors.orange[100]
                                : Colors.orange[50],
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.r),
                              side: BorderSide(
                                color: selectedAttendance == 'not-attending'
                                    ? Colors.orange[300]!
                                    : Colors.orange[200]!,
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
                                  color: Colors.orange[700],
                                ),
                              ),
                              Icon(
                                Icons.arrow_drop_down,
                                color: Colors.orange[700],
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
                            if (selectedAttendance == 'not-attending') {
                              if (selectedReason == null ||
                                  selectedReason!.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Please select a reason for absence',
                                    ),
                                    backgroundColor: Colors.orange,
                                  ),
                                );
                                return;
                              }
                            }

                            _submitAttendance(
                              sessionId,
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
    String status,
    String? reason,
  ) async {
    try {
      debugPrint(
        '📤 Submitting Match Attendance: ID=$sessionId, Status=$status',
      );

      if (sessionId.contains('dummy')) {
        if (!mounted) return;
        setState(() {
          attendanceStatus[sessionId] = status;
          if (status == 'not-attending' && reason != null) {
            reasonForAbsence[sessionId] = reason;
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Dummy match attendance updated locally'),
            backgroundColor: Colors.blue,
            duration: Duration(seconds: 2),
          ),
        );
        return;
      }

      final token = storageService.authToken;
      if (token == null || token.isEmpty)
        throw Exception('Missing authentication token');

      final requestBody = <String, dynamic>{
        'isAttending': status == 'attending',
      };

      if (status == 'not-attending') {
        requestBody['absenceReason'] = reason ?? '';
      }

      debugPrint('📤 Request Payload: $requestBody');
      debugPrint('📤 Endpoint: ${Urls.submitMatchPlayerResponse(sessionId)}');

      final response = await _dio.put(
        Urls.submitMatchPlayerResponse(sessionId),
        data: requestBody,
        options: dio.Options(
          headers: {
            'Authorization': token.startsWith('Bearer')
                ? token
                : 'Bearer $token',
          },
          contentType: 'application/json',
        ),
      );

      debugPrint('📥 Response Status: ${response.statusCode}');
      debugPrint('📥 Response Data: ${response.data}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (!mounted) return;
        setState(() {
          attendanceStatus[sessionId] = status;
          if (status == 'not-attending' && reason != null) {
            reasonForAbsence[sessionId] = reason;
          }
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Match attendance marked successfully'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        throw Exception('Failed with status: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error submitting match attendance: $e');
      if (mounted) {
        String errorMsg = 'Failed to submit attendance';
        if (e is dio.DioException) {
          errorMsg = e.response?.data?['message'] ?? e.message ?? errorMsg;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }
}
