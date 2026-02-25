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
  final Map<String, String?> attendanceStatus = {};
  final Map<String, String> reasonForAbsence = {};

  late Dio _dio;
  final storageService = StorageService();
  List<dynamic> sessions = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _dio = Dio(BaseOptions(baseUrl: Urls.baseUrl));
    _fetchSessions();
  }

  Future<Response?> _safeGet(String url, String token) async {
    try {
      final res = await _dio.get(
        url,
        options: Options(headers: {'Authorization': token}),
      );
      return res;
    } catch (e) {
      debugPrint('GET error for $url: $e');
      return null;
    }
  }

  Future<void> _fetchSessions() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      final token = storageService.authToken;
      final teamId = storageService.teamId;
      final playerId = storageService.playerId;

      if (token == null || teamId == null || playerId == null) {
        throw Exception('Missing auth/team/player info');
      }

      final resp = await _safeGet(
        Urls.getUpcommingCompletedSessions(teamId, playerId),
        token,
      );
      final allSessions = <dynamic>[];
      if (resp != null) {
        final data = resp.data;
        final list = data is List ? data : data['data'] ?? [];
        if (list is List) allSessions.addAll(list);
      }

      final filtered = <dynamic>[];
      for (var s in allSessions) {
        final status = s['status']?.toString().toLowerCase() ?? '';
        final matches = widget.sessionType == 'completed'
            ? status == 'completed'
            : status != 'completed';
        if (!matches) continue;

        // attendance
        final sid = s['_id'] ?? s['id'] ?? '';
        if (sid.isNotEmpty) {
          final attendance = s['attendance'];
          if (attendance is List) {
            for (var rec in attendance) {
              if (rec is Map) {
                final pid = rec['player']?['_id'] ?? rec['playerId'];
                if (pid == playerId) {
                  final isAtt = rec['isAttending'];
                  if (isAtt == true) attendanceStatus[sid] = 'attending';
                  if (isAtt == false) attendanceStatus[sid] = 'not-attending';
                  if (rec['absenceReason'] != null) {
                    reasonForAbsence[sid] = rec['absenceReason'];
                  }
                }
              }
            }
          }
        }

        filtered.add(s);
      }

      if (widget.sessionType == 'upcoming') {
        filtered.sort((a, b) {
          final da = DateTime.tryParse(a['datetime'] ?? '') ?? DateTime.now();
          final db = DateTime.tryParse(b['datetime'] ?? '') ?? DateTime.now();
          return da.compareTo(db);
        });
      } else {
        filtered.sort((a, b) {
          final da = DateTime.tryParse(a['datetime'] ?? '') ?? DateTime.now();
          final db = DateTime.tryParse(b['datetime'] ?? '') ?? DateTime.now();
          return db.compareTo(da);
        });
      }

      setState(() {
        sessions = filtered;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = 'Failed to load sessions: $e';
        isLoading = false;
      });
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
      final resp = await _dio.delete(
        endpoint,
        options: Options(headers: {'Authorization': token}),
      );
      if (resp.statusCode == 200) {
        setState(() {
          sessions.removeWhere((s) => (s['_id'] ?? s['id']) == sessionId);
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

  void _showCancelSessionDialog(
    BuildContext context,
    String sessionId,
    String sessionType,
    dynamic session,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Session'),
        content: Text(
          'Are you sure you want to cancel this ${session['type']} session?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _deleteSession(sessionId, sessionType);
            },
            child: const Text('Yes', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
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
          ? const Center(child: CircularProgressIndicator())
          : (errorMessage != null)
          ? Center(
              child: Text(
                errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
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
                final sType = session['type'] ?? 'Session';
                final dateTime = session['datetime'] != null
                    ? DateTime.tryParse(session['datetime']) ?? DateTime.now()
                    : DateTime.now();
                final location = session['locationName'] ?? 'TBD';
                final description = session['note'] ?? '';
                final intensity = session['intensity'] ?? 'unknown';
                final duration = session['durationInMinutes'] ?? 0;

                return GestureDetector(
                  onLongPress: () {
                    if (widget.sessionType == 'upcoming') {
                      _showCancelSessionDialog(
                        context,
                        sessionId,
                        sType,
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
                      onTap: () => Get.toNamed(
                        '/session-page',
                        arguments: {
                          'sessionId': sessionId,
                          'sessionType': sType,
                          'isPlayerView': true,
                        },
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
                                    color: Colors.green[100],
                                    borderRadius: BorderRadius.circular(4.r),
                                  ),
                                  child: Text(
                                    sType,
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
                                  '💪 ${intensity.isNotEmpty ? '${intensity[0].toUpperCase()}${intensity.substring(1)}' : 'Unknown'}',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 12.h),
                            const Divider(height: 1, color: Colors.grey),
                            SizedBox(height: 10.h),
                            if (status == null) ...[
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
                                      ),
                                      onPressed: () =>
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text('View coming soon'),
                                            ),
                                          ),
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
                              ),
                            ] else if (status == 'attending') ...[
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
                                      ),
                                      onPressed: () =>
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text('View coming soon'),
                                            ),
                                          ),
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
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12.w,
                                      vertical: 8.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.green[50],
                                      borderRadius: BorderRadius.circular(6.r),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.check_circle,
                                          color: Colors.green[700],
                                          size: 16.sp,
                                        ),
                                        SizedBox(width: 8.w),
                                        Text(
                                          'Attending',
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.green[800],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ] else if (status == 'not-attending') ...[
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
                                      ),
                                      onPressed: () =>
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text('View coming soon'),
                                            ),
                                          ),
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
                                  SizedBox(width: 8.w),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12.w,
                                      vertical: 8.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.orange[50],
                                      borderRadius: BorderRadius.circular(6.r),
                                    ),
                                    child: Text(
                                      reasonForAbsence[sessionId] ??
                                          'Not attending',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: Colors.orange[800],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ] else ...[
                              const SizedBox.shrink(),
                            ],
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
}
