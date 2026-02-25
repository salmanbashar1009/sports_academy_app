import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/utils.dart';
import '../../../data/models/analytics/player_analytics_model.dart';
import '../controllers/individual_analysis_controller.dart';
import '../../../routes/app_pages.dart';

class IndividualAnalysisScreen extends GetView<IndividualAnalysisController> {
  const IndividualAnalysisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () {
            Get.back();
          },
          icon: Icon(Icons.arrow_back, color: Colors.black),
        ),
        title: Text('Player Analytics', style: context.textTheme.titleMedium),
      ),
      body: Obx(() {
        // Show loading indicator
        if (controller.isLoading.value) {
          return Center(
            child: CircularProgressIndicator(color: Color(0xFF2F7FA6)),
          );
        }

        // Show error if no data
        if (controller.playerAnalytics.value == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No analytics data available',
                    style: context.textTheme.titleMedium!.copyWith(
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final analytics = controller.playerAnalytics.value!;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(14.0),
          child: Column(
            children: [
              // Player Header with Avatar
              GestureDetector(
                onTap: () {
                  Get.toNamed(
                    Routes.PLAYER_PROFILE,
                    parameters: {'playerId': controller.playerId},
                  );
                },
                child: Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Color(0xff2F7FA6).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: Color(0xFF2F7FA6),
                        backgroundImage:
                            controller.playerImageUrl != null &&
                                controller.playerImageUrl!.isNotEmpty
                            ? NetworkImage(controller.playerImageUrl!)
                            : null,
                        child:
                            controller.playerImageUrl == null ||
                                controller.playerImageUrl!.isEmpty
                            ? Text(
                                controller.playerName.isNotEmpty
                                    ? controller.playerName[0].toUpperCase()
                                    : '?',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                            : null,
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              controller.playerName,
                              style: context.textTheme.titleLarge!.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Player Analytics',
                              style: context.textTheme.bodyMedium!.copyWith(
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),

              // Header
              Text(
                '🏟️ Select a Match to View Analytics',
                style: context.textTheme.titleMedium,
              ),
              SizedBox(height: 10),

              // Match List
              if (analytics.playerMatches.isNotEmpty)
                ...analytics.playerMatches.map((match) {
                  return Column(
                    children: [
                      _buildMatchCard(context, match),
                      SizedBox(height: 15),
                    ],
                  );
                })
              else
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: Color(0xff2F7FA6).withOpacity(0.1),
                  ),
                  child: Text(
                    'No matches found',
                    style: context.textTheme.bodyLarge!.copyWith(
                      color: Colors.grey,
                    ),
                  ),
                ),

              SizedBox(height: 20),

              // Attendance Percentage Card
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(15),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Color(0xff2F7FA6).withOpacity(0.1),
                ),
                child: Column(
                  children: [
                    Text(
                      'Attendance Percentage',
                      style: context.textTheme.titleMedium,
                    ),
                    SizedBox(height: 10),
                    Text(
                      '${analytics.attendanceSummary.overallPercentage.toInt()}%',
                      style: context.textTheme.headlineMedium!.copyWith(
                        color: Color(0xff1E546E),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 15),
                    // Breakdown
                    _buildAttendanceRow(
                      'Match',
                      analytics.attendanceSummary.matchAttendance,
                    ),
                    SizedBox(height: 8),
                    _buildAttendanceRow(
                      'Training',
                      analytics.attendanceSummary.trainingAttendance,
                    ),
                    SizedBox(height: 8),
                    _buildAttendanceRow(
                      'GYM',
                      analytics.attendanceSummary.gymAttendance,
                    ),
                    SizedBox(height: 8),
                    _buildAttendanceRow(
                      'Recovery',
                      analytics.attendanceSummary.recoveryAttendance,
                    ),
                  ],
                ),
              ),

              SizedBox(height: 20),

              // Personal Sessions
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(15),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Color(0xff2F7FA6).withOpacity(0.1),
                ),
                child: Column(
                  children: [
                    Text(
                      'Personal Sessions',
                      style: context.textTheme.titleMedium,
                    ),
                    SizedBox(height: 5),
                    Text(
                      '${analytics.personalSessions}',
                      style: context.textTheme.headlineMedium!.copyWith(
                        color: Color(0xff1E546E),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 20),

              // Last Active
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(15),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Color(0xff2F7FA6).withOpacity(0.1),
                ),
                child: Column(
                  children: [
                    Text('Last Active', style: context.textTheme.titleMedium),
                    SizedBox(height: 5),
                    Text(
                      _formatLastActive(analytics.lastActiveDate),
                      style: context.textTheme.titleMedium!.copyWith(
                        color: Color(0xff1E546E),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildMatchCard(BuildContext context, match) {
    final matchDate = match.matchDate;
    final formattedDate = matchDate != null
        ? DateFormat('MMM dd, yyyy').format(matchDate)
        : 'Date not available';

    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Color(0xff2F7FA6).withOpacity(0.1),
      ),
      child: Column(
        children: [
          IconTextRow(
            icon: Icons.sports_football,
            text: 'vs ${match.opponentTeamName}',
          ),
          SizedBox(height: 10),
          IconTextRow(icon: Icons.calendar_month, text: 'Date: $formattedDate'),
          SizedBox(height: 10),
          IconTextRow(
            icon: Icons.location_on_outlined,
            text: match.locationName,
          ),
          SizedBox(height: 10),
          IconTextRow(
            icon: Icons.emoji_events,
            text: 'Type: ${match.formattedCompetition}',
          ),
          SizedBox(height: 15),
          Utils.primaryButton(
            context: context,
            backgroundColor: AppColors.secondaryColor,
            radius: 16.r,
            title: 'View Analytics',
            fontSize: 16.sp,
            textColor: AppColors.primaryColor,
            onTap: () async {
              // Show loading dialog
              Get.dialog(
                Center(
                  child: Container(
                    padding: EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(color: Color(0xFF2F7FA6)),
                        SizedBox(height: 16),
                        Text(
                          'Loading match statistics...',
                          style: context.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
                barrierDismissible: false,
              );

              // Fetch match stats
              final stats = await controller.fetchMatchStats(match.id);

              // Close loading dialog
              Get.back();

              // Show stats dialog if data loaded successfully
              if (stats != null) {
                _showMatchStatsDialog(context, match, stats);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceRow(String label, AttendanceStats stats) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(fontSize: 14, color: Colors.grey[700]),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${stats.percentage.toInt()}%',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xff1E546E),
              ),
            ),
            Text(
              '${stats.attended}/${stats.total}',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
      ],
    );
  }

  String _formatLastActive(DateTime? date) {
    if (date == null) return 'Not available';

    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        return '${difference.inMinutes} minutes ago';
      }
      return '${difference.inHours} hours ago';
    } else if (difference.inDays == 1) {
      return '1 day ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return DateFormat('MMM dd, yyyy').format(date);
    }
  }

  void _showMatchStatsDialog(BuildContext context, match, stats) {
    Get.dialog(
      AlertDialog(
        scrollable: true,
        contentPadding: EdgeInsets.all(16),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Player performance analytics for the selected match.',
              style: context.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16),
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Color(0xff2F7FA6).withOpacity(.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '🤾‍♀️ Player Analytics Dashboard',
                    style: context.textTheme.titleMedium!.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 16),

                  // Stats Grid
                  _buildStatsRow(
                    context,
                    'Goals',
                    stats.getStatValue('Goals'),
                    'Pick & Go',
                    stats.getStatValue('Pick & Go'),
                  ),
                  SizedBox(height: 12),
                  _buildStatsRow(
                    context,
                    'Conversions Scored',
                    stats.getStatValue('Conversions Scored'),
                    'Penalties Scored',
                    stats.getStatValue('Penalties Scored'),
                  ),
                  SizedBox(height: 12),
                  _buildStatsRow(
                    context,
                    'Drop Goals',
                    stats.getStatValue('Drop Goals'),
                    'Minutes Played',
                    stats.getStatValue('Minutes Played'),
                  ),
                  SizedBox(height: 12),
                  _buildStatsRow(
                    context,
                    'Carries',
                    stats.getStatValue('Carries'),
                    'Metres Gained',
                    stats.getStatValue('Metres Gained'),
                  ),
                  SizedBox(height: 12),
                  _buildStatsRow(
                    context,
                    'Passes Completed',
                    stats.getStatValue('Passes Completed'),
                    'Offloads',
                    stats.getStatValue('Offloads'),
                  ),
                  SizedBox(height: 12),
                  _buildStatsRow(
                    context,
                    'Tackles Made',
                    stats.getStatValue('Tackles Made'),
                    'Tackles Missed',
                    stats.getStatValue('Tackles Missed'),
                  ),
                  SizedBox(height: 12),
                  _buildStatsRow(
                    context,
                    'Turnovers Won',
                    stats.getStatValue('Turnovers Won'),
                    'Turnovers Conceded',
                    stats.getStatValue('Turnovers Conceded'),
                  ),
                  SizedBox(height: 12),
                  _buildStatsRow(
                    context,
                    'Rucks Hit',
                    stats.getStatValue('Rucks Hit'),
                    'Mauls Involved',
                    stats.getStatValue('Mauls Involved'),
                  ),
                  SizedBox(height: 12),
                  _buildStatsRow(
                    context,
                    'Lineouts Won',
                    stats.getStatValue('Lineouts Won'),
                    'Kicks in Play',
                    stats.getStatValue('Kicks in Play'),
                  ),
                  SizedBox(height: 12),
                  _buildStatsRow(
                    context,
                    'Kicking Metres',
                    stats.getStatValue('Kicking Metres'),
                    'Penalties Conceded',
                    stats.getStatValue('Penalties Conceded'),
                  ),
                  SizedBox(height: 12),

                  // Yellow and Red Cards
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Yellow Cards',
                              style: context.textTheme.bodyLarge!.copyWith(
                                color: Color(0xff1E546E),
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              stats.getStatValue('Yellow Cards') > 0
                                  ? 'Yes'
                                  : 'No',
                              style: context.textTheme.bodyLarge!.copyWith(
                                color: Color(0xff1E546E),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Red Cards',
                              style: context.textTheme.bodyLarge!.copyWith(
                                color: Color(0xff1E546E),
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              stats.getStatValue('Red Cards') > 0
                                  ? 'Yes'
                                  : 'No',
                              style: context.textTheme.bodyLarge!.copyWith(
                                color: Color(0xff1E546E),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsRow(
    BuildContext context,
    String label1,
    double value1,
    String label2,
    double value2,
  ) {
    return Row(
      children: [
        Expanded(child: _buildStatField(context, label1, value1)),
        SizedBox(width: 12),
        Expanded(child: _buildStatField(context, label2, value2)),
      ],
    );
  }

  Widget _buildStatField(BuildContext context, String label, double value) {
    // Format value - if it's a whole number, show without decimals
    final displayValue = value % 1 == 0
        ? value.toInt().toString()
        : value.toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.textTheme.bodyMedium!.copyWith(
            color: Color(0xff1E546E),
          ),
        ),
        SizedBox(height: 6),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Color(0xff1E546E)),
            color: Colors.white,
          ),
          child: Text(displayValue, style: context.textTheme.bodyMedium),
        ),
      ],
    );
  }
}

class IconTextRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const IconTextRow({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, size: 22, color: Color(0xff1E546E)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
        ),
      ],
    );
  }
}
