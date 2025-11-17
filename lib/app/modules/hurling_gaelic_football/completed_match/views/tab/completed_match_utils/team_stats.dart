import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football/completed_match/views/tab/completed_match_utils/stat_item_model.dart';
import 'package:flutter/material.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football/widgets/add_custom_statistics.dart';
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football/widgets/compare_oposition_dialog.dart';
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football/widgets/sports_stats_container.dart';
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football/widgets/stats_checkbox_list_container.dart';
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football/widgets/stats_container.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
class TeamStats extends StatefulWidget {
  const TeamStats({super.key});

  @override
  State<TeamStats> createState() => _TeamStatsState();
}

class _TeamStatsState extends State<TeamStats> {
  String? selectedPlayer;
  final List<String> playerList = ['Club 1', 'Club 2', 'Club 3'];
  final TextEditingController dsNotesController = TextEditingController();
  bool dsStatsExpanded = false;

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

  final List<StatItem1> stats = [
  StatItem1(label: 'Goals', isChecked: true, value: '', isStarred: false),
  StatItem1(label: 'Assists', isChecked: true, value: '', isStarred: false),
  StatItem1(label: 'Tackles', isChecked: true, value: '', isStarred: false),
  StatItem1(label: 'Points Scored', isChecked: true, value: '', isStarred: false),
  StatItem1(label: 'Lost Possession', isChecked: false, value: '', isStarred: false),
  StatItem1(label: 'Wides', isChecked: true, value: '', isStarred: false),
  StatItem1(label: 'Turnovers Won', isChecked: true, value: '', isStarred: false),
  StatItem1(label: 'Puckouts Won', isChecked: true, value: '', isStarred: false),
  StatItem1(label: 'Possessions', isChecked: true, value: '', isStarred: false),
  StatItem1(label: 'Frees Conceded', isChecked: false, value: '', isStarred: false),
  StatItem1(label: 'Work Rate', isChecked: true, value: '', isStarred: false),
  StatItem1(label: 'Minutes Played', isChecked: false, value: '', isStarred: false),
  StatItem1(label: 'Frees Taken', isChecked: true, value: '', isStarred: false),
  StatItem1(label: 'Frees Won', isChecked: true, value: '', isStarred: false),
  StatItem1(label: 'Yellow Cards', isChecked: true, value: '', isStarred: false),
  StatItem1(label: 'Red Cards', isChecked: true, value: '', isStarred: false),
];

  @override
  void initState() {
    super.initState();
    selectedPlayer = playerList.first; // Set default to first player
  }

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
                          team1Name: 'Realmadrid',
                          team1Logo: 'assets/icons/real_madrid_cf_symbol.png',
                          team2Name: 'Barcelona',
                          team2Logo: 'assets/icons/fc_barcelona_crest.png',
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
                    'assets/icons/real_madrid_cf_symbol.png',
                    width: 56.r,
                    height: 56.r,
                  ),
                  Spacer(),
                  Text(
                    'Real Madrid CF',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textColor,
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
        
            //player stats dropdown
            SizedBox(height: 16.h),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        dsStatsExpanded = !dsStatsExpanded;
                      });
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.r,
                        vertical: 12.r,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Select Stats',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: AppColors.textColor,
                            ),
                          ),
                          Spacer(),
                          Icon(
                            dsStatsExpanded
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            color: AppColors.textColor,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (dsStatsExpanded) ...[SizedBox(height: 10), StatsListContainer()],
            SizedBox(height: 16.h),
        
            // Sports Stats Container
            SportsStatsContainer(),
            SizedBox(height: 12.h),
        
            // Add Custom Stat Section
            Text(
              'Add Custom Stat',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1a1a1a),
              ),
            ),
            SizedBox(height: 8.h),
            GestureDetector(
              onTap: () {
                // Handle add custom stat
                showDialog(
                  context: context,
                  builder: (context) => const AddCustomStatisticsDialog(),
                ).then((result) {
                  if (result != null) {
                    // Only go back after dialog is closed and we have a result
                    Get.back();
                  }
                });
              },
              child: DottedBorder(
                options: RoundedRectDottedBorderOptions(
                  dashPattern: [2, 2],
                  strokeWidth: 2,
                  color: Color(0xFF6C7278),
                  radius: Radius.circular(8.r),
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 11.5.h,
                  ),
                ),
                child: SizedBox(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add, color: Color(0xFF7C6EBD), size: 20.r),
                      SizedBox(width: 6.w),
                      Text(
                        'Add Custom Stat',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Color(0xFF0A0A0A).withAlpha(128),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 24),
        
            // Match Notes Section
            Text(
              'Match Notes',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1a1a1a),
              ),
            ),
            SizedBox(height: 8.h),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: TextField(
                controller: dsNotesController,
                maxLines: 2,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textColor,
                ),
                decoration: InputDecoration(
                  hintText: 'Additional notes about the match...',
                  hintStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textColor.withAlpha(80),
                  ),
        
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(16),
                ),
              ),
            ),
            SizedBox(height: 16.h),
        
            //publish & save draft buttons
            Row(
              children: [
                Expanded(
                  child: _buildStatButton(
                    context: context,
                    label: 'Publish Stats',
                    onTap: () {},
                    tColor: AppColors.textColor,
                    bgColor: AppColors.tertiaryColor,
                  ),
                ),
                SizedBox(width: 15.w),
                Expanded(
                  child: _buildStatButton(
                    context: context,
                    label: 'Save Draft',
                    onTap: () {},
                    tColor: AppColors.primaryColor,
                    bgColor: AppColors.secondaryColor,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
        
            // Stats Container
            StatsContainer(stats: playerStats2),
          ],
        ),
      ),
    );
  
  }

  Widget _buildStatButton({
    required BuildContext context,
    String icon = '',
    required String label,
    required VoidCallback onTap,
    required Color tColor,
    required Color? bgColor,
  }) {
    return Utils.primaryButton(
      context: context,
      onTap: onTap,
      backgroundColor: bgColor,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon.isNotEmpty)
            Image.asset(icon, width: 18.r, height: 18.r, color: tColor),
          if (icon.isNotEmpty) SizedBox(width: 8.w),
          Center(
            child: Text(
              textAlign: TextAlign.center,
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: tColor,
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
