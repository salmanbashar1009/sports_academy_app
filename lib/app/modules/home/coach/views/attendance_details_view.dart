import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../controllers/home_controller.dart';

class AttendanceDetailsView extends StatelessWidget {
  final String type; // 'match', 'training', 'gym', 'recovery', 'overall'

  const AttendanceDetailsView({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomeController>();

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(70.h),
        child: Utils.buildAppBarTitle(
          context: context,
          title: type.toLowerCase() == 'overall'
              ? 'Overall Attendance'
              : '${type.capitalize!} Attendance Details',
          icon: Icons.analytics,
          textColor: Colors.black,
        ),
      ),
      body: Obx(() {
        final attendanceData = controller.attendanceData.value;
        if (attendanceData == null) {
          return const Center(child: Text('No data available'));
        }

        // For overall view, show all sections
        if (type.toLowerCase() == 'overall') {
          return _buildOverallView(context, attendanceData);
        }

        // Get the appropriate list based on type
        final playersList = _getPlayersList(attendanceData);
        if (playersList.isEmpty) {
          return Center(
            child: Text('No ${type.toLowerCase()} attendance records'),
          );
        }

        final average = _getAverage(attendanceData);

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with summary stats
              _buildHeaderSummary(context, average, playersList.length),
              SizedBox(height: 20.h),

              // Player list
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Text(
                  'Player Attendance',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SizedBox(height: 12.h),

              ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: playersList.length,
                itemBuilder: (context, index) {
                  final attendance = playersList[index];
                  return _buildPlayerAttendanceCard(
                    context,
                    attendance.player.fullName,
                    attendance.attendancePercentage ?? 0,
                  );
                },
              ),
              SizedBox(height: 30.h),
            ],
          ),
        );
      }),
    );
  }

  List<dynamic> _getPlayersList(dynamic attendanceData) {
    switch (type.toLowerCase()) {
      case 'match':
        return attendanceData.matchSessionsAttendances;
      case 'training':
        return attendanceData.trainingSessionAttendances;
      case 'gym':
        return attendanceData.gymSessionAttendances;
      case 'recovery':
        return attendanceData.recoverySessionAttendances;
      default:
        return [];
    }
  }

  double _getAverage(dynamic attendanceData) {
    switch (type.toLowerCase()) {
      case 'match':
        return attendanceData.matchAverage;
      case 'training':
        return attendanceData.trainingAverage;
      case 'gym':
        return attendanceData.gymAverage;
      case 'recovery':
        return attendanceData.recoveryAverage;
      default:
        return 0;
    }
  }

  Widget _buildHeaderSummary(
    BuildContext context,
    double average,
    int totalPlayers,
  ) {
    final Color headerColor = _getHeaderColor(type);

    return Container(
      margin: EdgeInsets.all(16.w),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        gradient: _getHeaderGradient(type),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Average Attendance',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: headerColor.withAlpha(179),
                  fontSize: 11.sp,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                '${average.toStringAsFixed(1)}%',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: headerColor,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Total Players',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: headerColor.withAlpha(179),
                  fontSize: 11.sp,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                '$totalPlayers',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: headerColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerAttendanceCard(
    BuildContext context,
    String playerName,
    double attendance,
  ) {
    final Color statusColor = attendance >= 75
        ? Colors.green
        : attendance >= 50
        ? Colors.orange
        : Colors.red;

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  playerName,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4.h),
                Text(
                  'Attendance Rate',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: Colors.grey),
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: statusColor.withAlpha(25),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Text(
              '${attendance.toStringAsFixed(0)}%',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverallView(BuildContext context, dynamic attendanceData) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionWithPlayers(
            context,
            'Match Sessions',
            attendanceData.matchSessionsAttendances,
            attendanceData.matchAverage,
            'match',
          ),
          _buildSectionWithPlayers(
            context,
            'Training Sessions',
            attendanceData.trainingSessionAttendances,
            attendanceData.trainingAverage,
            'training',
          ),
          _buildSectionWithPlayers(
            context,
            'Gym Sessions',
            attendanceData.gymSessionAttendances,
            attendanceData.gymAverage,
            'gym',
          ),
          _buildSectionWithPlayers(
            context,
            'Recovery Sessions',
            attendanceData.recoverySessionAttendances,
            attendanceData.recoveryAverage,
            'recovery',
          ),
          SizedBox(height: 30.h),
        ],
      ),
    );
  }

  Widget _buildSectionWithPlayers(
    BuildContext context,
    String sectionTitle,
    List<dynamic> players,
    double average,
    String sessionType,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: EdgeInsets.only(top: 20.h, left: 16.w, right: 16.w),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          decoration: BoxDecoration(
            gradient: _getHeaderGradient(sessionType),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    sectionTitle,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: _getHeaderColor(sessionType),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    '${average.toStringAsFixed(1)}% Average',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: _getHeaderColor(sessionType).withAlpha(179),
                      fontSize: 10.sp,
                    ),
                  ),
                ],
              ),
              Text(
                '${players.length} Players',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: _getHeaderColor(sessionType).withAlpha(179),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: players.length,
            itemBuilder: (context, index) {
              final attendance = players[index];
              return _buildPlayerAttendanceCard(
                context,
                attendance.player.fullName,
                attendance.attendancePercentage ?? 0,
              );
            },
          ),
        ),
      ],
    );
  }

  Color _getHeaderColor(String sessionType) {
    switch (sessionType.toLowerCase()) {
      case 'match':
        return const Color(0xFF2D5016);
      case 'training':
        return const Color(0xFF79573F);
      case 'gym':
        return const Color(0xFF6B4423);
      case 'recovery':
        return const Color(0xFF2D5016);
      default:
        return const Color(0xFF79573F);
    }
  }

  LinearGradient _getHeaderGradient(String sessionType) {
    switch (sessionType.toLowerCase()) {
      case 'match':
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFD4EDDA), Color(0xFFEDF7EF)],
        );
      case 'training':
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE5D4ED), Color(0xFFF5EEFA)],
        );
      case 'gym':
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFE5D9), Color(0xFFFFF5F0)],
        );
      case 'recovery':
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFD4EDDA), Color(0xFFEDF7EF)],
        );
      default:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE5D4ED), Color(0xFFF5EEFA)],
        );
    }
  }
}
