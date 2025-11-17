import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football/completed_match/views/tab/completed_match_utils/stat_item_model.dart';
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football/widgets/compare_oposition_dialog.dart';
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football/widgets/stats_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OppositionStats extends StatefulWidget {
  const OppositionStats({super.key});

  @override
  State<OppositionStats> createState() => _OppositionStatsState();
}

class _OppositionStatsState extends State<OppositionStats> {

  final List<StatItem1> playerStats2 = [
    StatItem1(label: "Goals", value: "2", isStarred: true),
    StatItem1(label: "Points Scored", value: "2", isStarred: true),
    StatItem1(label: "Assists", value: "1", isStarred: true),
    StatItem1(label: "Lost Possession", value: "0"),
    StatItem1(label: "Tackles", value: "2"),
    StatItem1(label: "Wides", value: "8.8 km"),
    StatItem1(label: "Turnovers Won", value: "1"),
    StatItem1(label: "Puckouts Won", value: "2"),
    StatItem1(label: "Possessions", value: "7.5 km"),
    StatItem1(label: "Frees Conceded", value: "0"),
    StatItem1(label: "Work Rate", value: "5"),
    StatItem1(label: "Minutes Played", value: "6"),
    StatItem1(label: "Frees Taken", value: "2"),
    StatItem1(label: "Frees Won", value: "1"),
    StatItem1(label: "Yellow Cards", value: "Yes"),
    StatItem1(label: "Red Cards", value: "No"),
  ];

  @override
  Widget build(BuildContext context) {
    return     
    Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF2F7FA6).withAlpha(13),
            Color(0xFF2F7FA6).withAlpha(51),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(8.0.r),
      ),
      child: Padding(
        padding: const EdgeInsets.only(left: 15.0, right: 15.0, top: 15.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //team stats header
            Row(
              children: [
                Image.asset(
                  'assets/icons/target_board.png',
                  width: 16.r,
                  height: 16.r,
                  color: AppColors.textColor,
                ),
                SizedBox(width: 8.w),
                Text(
                  'Team Stats',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textColor,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Spacer(),
                Utils.primaryButton(
                  height: 35.h,
                  width: 120.w,
                  context: context,
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => OppositionStatisticsDialog(
                        statistics: OppositionStatistics(
                          team1Name: 'Barcelona',
                          team1Logo:  'assets/icons/fc_barcelona_crest.png',
                          team2Name: 'Realmadrid',
                          team2Logo: 'assets/icons/real_madrid_cf_symbol.png',
                          matchTime: '00:45:41',
                          team1Possession: 55,
                          team2Possession: 42,
                          team1ShotsOnTarget: 14,
                          team2ShotsOnTarget: 9,
                          team1Tackles: 128,
                          team2Tackles: 115,
                          team1TurnoversWon: 7,
                          team2TurnoversWon: 5,
                          team1TurnoversLost: 7,
                          team2TurnoversLost: 5,
                          team1ScoringEfficiency: 50,
                          team2ScoringEfficiency: 40,
                          team1Penalties: 6,
                          team2Penalties: 8,
                        ),
                      ),
                    );
                    // Handle compare action
                  },
                  child: Text(
                    'Compare',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.primaryColor,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  backgroundColor: AppColors.secondaryColor,
                ),
              ],
            ),
            SizedBox(height: 16.h),
        
            // Statistics and time period
            Center(
              child: Text(
                textAlign: TextAlign.center,
                'Statistics',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textColor,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(height: 5.h),
            Center(
              child: Text(
                textAlign: TextAlign.center,
                '00.45.41',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Color(0xFF97A491),
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            SizedBox(height: 10.h),
        
            //club and name stats
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 5.0.w),
              child: Row(
                children: [
                  //logo and name
                  Image.asset(
                    'assets/icons/fc_barcelona_crest.png',
                    width: 56.r,
                    height: 56.r,
                  ),
                  Spacer(),
                  Text(
                    'Barcelona',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textColor,
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),
        
            // Stats Container
            StatsContainer(stats: playerStats2),
          ],
        ),
      ),
    );
  
  }
}