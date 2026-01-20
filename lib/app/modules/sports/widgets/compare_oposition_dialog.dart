// ignore_for_file: use_super_parameters

import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';

class OppositionStatistics {
  final String team1Name;
  final String team1Logo;
  final String team2Name;
  final String team2Logo;
  final String matchTime;
  final int team1Possession;
  final int team2Possession;
  final int team1ShotsOnTarget;
  final int team2ShotsOnTarget;
  final int team1Tackles;
  final int team2Tackles;
  final int team1TurnoversWon;
  final int team2TurnoversWon;
  final int team1TurnoversLost;
  final int team2TurnoversLost;
  final int team1ScoringEfficiency;
  final int team2ScoringEfficiency;
  final int team1Penalties;
  final int team2Penalties;

  OppositionStatistics({
    required this.team1Name,
    required this.team1Logo,
    required this.team2Name,
    required this.team2Logo,
    required this.matchTime,
    required this.team1Possession,
    required this.team2Possession,
    required this.team1ShotsOnTarget,
    required this.team2ShotsOnTarget,
    required this.team1Tackles,
    required this.team2Tackles,
    required this.team1TurnoversWon,
    required this.team2TurnoversWon,
    required this.team1TurnoversLost,
    required this.team2TurnoversLost,
    required this.team1ScoringEfficiency,
    required this.team2ScoringEfficiency,
    required this.team1Penalties,
    required this.team2Penalties,
  });
}

class OppositionStatisticsDialog extends StatelessWidget {
  final OppositionStatistics statistics;

  const OppositionStatisticsDialog({Key? key, required this.statistics})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.primaryColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Container(
        width: 320.w,
        padding: EdgeInsets.all(20.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.visibility_outlined,
                      size: 20.r,
                      color: AppColors.textColor,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      'Opposition Statistics',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textColor,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: () => Navigator.of(context).pop(),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // STATISTICS Label and Time
            Text(
              'STATISTICS',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.textColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              statistics.matchTime,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 12.sp,
                color: AppColors.textColor,
              ),
            ),
            const SizedBox(height: 16),

            // Team Logos and Names
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildTeamHeader(statistics.team1Logo, statistics.team1Name),
                _buildTeamHeader(statistics.team2Logo, statistics.team2Name),
              ],
            ),
            const SizedBox(height: 20),

            Column(
              spacing: 4,
              children: [
                _buildStatRow(
                  context,
                  statistics.team1Possession.toString(),
                  'Possession (%)',
                  statistics.team2Possession.toString(),
                ),
                _buildStatRow(
                  context,
                  statistics.team1ShotsOnTarget.toString(),
                  'Shots on Target',
                  statistics.team2ShotsOnTarget.toString(),
                ),
                _buildStatRow(
                  context,
                  statistics.team1Tackles.toString(),
                  'Tackles',
                  statistics.team2Tackles.toString(),
                ),
                _buildStatRow(
                  context,
                  statistics.team1TurnoversWon.toString(),
                  'Turnovers Won',
                  statistics.team2TurnoversWon.toString(),
                ),
                _buildStatRow(
                  context,
                  statistics.team1TurnoversLost.toString(),
                  'Turnovers Lost',
                  statistics.team2TurnoversLost.toString(),
                ),
                _buildStatRow(
                  context,
                  '${statistics.team1ScoringEfficiency}%',
                  'Scoring Efficiency%',
                  '${statistics.team2ScoringEfficiency}%',
                ),
                _buildStatRow(
                  context,
                  statistics.team1Penalties.toString(),
                  'Penalties',
                  statistics.team2Penalties.toString(),
                  isLast: true,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTeamHeader(String logoPath, String teamName) {
    return Row(
      children: [
        // Check if it's a valid URL or asset path
        Utils.isValidImageUrl(logoPath)
            ? logoPath.startsWith('http')
                  ? Image.network(
                      logoPath,
                      width: 40,
                      height: 40,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildPlaceholderLogo();
                      },
                    )
                  : Image.asset(
                      logoPath,
                      width: 40,
                      height: 40,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildPlaceholderLogo();
                      },
                    )
            : _buildPlaceholderLogo(),
        SizedBox(width: 8.w),
        Text(
          teamName,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildPlaceholderLogo() {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.person, color: Colors.grey[600], size: 24),
    );
  }

  Widget _buildStatRow(
    BuildContext context,
    String leftValue,
    String label,
    String rightValue, {
    bool isLast = false,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isLast ? Colors.transparent : AppColors.textColor,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Text(
            leftValue,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: AppColors.textColor,
            ),
            textAlign: TextAlign.left,
          ),
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
                color: AppColors.textColor,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Text(
            rightValue,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.right,
          ),
        ],
      ),
    );
  }
}
