import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football/widgets/pstats_result_dialog.dart';
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football/widgets/sports_stats_container.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'add_custom_statistics.dart';

class PlayerStatsDialog extends StatefulWidget {
  const PlayerStatsDialog({super.key});

  @override
  State<PlayerStatsDialog> createState() => _PlayerStatsDialogState();
}

class _PlayerStatsDialogState extends State<PlayerStatsDialog> {
  String? selectedPlayer;
  List<String> stats = [];
  TextEditingController notesController = TextEditingController();
  bool sStatsExpanded = false;
  bool pStatsExpanded = false;

  final List<Map<String, String>> players = [
    {
      'id': '1',
      'name': 'Morphy Homer',
      'position': 'Counter Back',
      'avatar': 'assets/images/profile/Playerreq.jpg',
    },
    {
      'id': '2',
      'name': 'John Doe',
      'position': 'Forward',
      'avatar': 'assets/images/profile/Playerreq.jpg',
    },
  ];

  final List<String> priorityList = [
    'Shots',
    'Points Scored',
    'Lost Possession',
    'Interceptions',
  ];
  final List<String> availableStats = [
    'Goals',
    'Assists',
    'Passes',
    'Tackles',
    'Shots',
    'Points Scored',
    'Lost Possession',
    'Interceptions',
    'Fouls',
    'Yellow Cards',
    'Red Cards',
    'Saves',
    'Clearances',
    'Blocks',
    'Dribbles',
  ];

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Color(0xFFE8F0F7),
          borderRadius: BorderRadius.circular(16),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Select Player Section - Using Custom Dropdown
              Utils.customDropdownContainer(
                context: context,
                title: 'Select Player',
                value: selectedPlayer,
                items: players.map((p) => p['name']!).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedPlayer = value;
                  });
                },
                popupWidth: MediaQuery.of(context).size.width * 0.6,
                hintText: 'Choose a player',
                backgroundColor: Colors.white,
              ),
              SizedBox(height: 24),

              // Selected Player Section
              Text(
                'Selected Player',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1a1a1a),
                ),
              ),
              SizedBox(height: 5),
              if (selectedPlayer != null)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 5.h,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(3), // thickness of border
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white, // border color
                            width: 1.5, // border width
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 32,
                          backgroundImage: AssetImage(
                            players.firstWhere(
                              (p) => p['name'] == selectedPlayer,
                            )['avatar']!,
                          ),
                        ),
                      ),

                      SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            players.firstWhere(
                              (p) => p['name'] == selectedPlayer,
                            )['name']!,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textColor,
                            ),
                          ),
                          Text(
                            players.firstWhere(
                              (p) => p['name'] == selectedPlayer,
                            )['position']!,
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.textColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

              // Select Stats Section
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          sStatsExpanded = !sStatsExpanded;
                          if (sStatsExpanded) {
                            pStatsExpanded = false;
                          }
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
                              sStatsExpanded
                                  ? Icons.keyboard_arrow_up
                                  : Icons.keyboard_arrow_down,
                              color: AppColors.textColor,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  priorityList.isEmpty
                      ? SizedBox.shrink()
                      : SizedBox(width: 10.w),
                  priorityList.isEmpty
                      ? SizedBox.shrink()
                      : Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                pStatsExpanded = !pStatsExpanded;
                                if (pStatsExpanded) {
                                  sStatsExpanded = false;
                                }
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Priority Stats',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: AppColors.textColor,
                                    ),
                                  ),
                                  Spacer(),
                                  Icon(
                                    pStatsExpanded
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
              if (sStatsExpanded) ...[
                SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.only(
                          right: 25.r,
                          left: 25.r,
                          top: 25.r,
                        ),
                        child: ListView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: availableStats.length,
                          itemBuilder: (context, index) {
                            final stat = availableStats[index];
                            final isSelected = stats.contains(stat);

                            return CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                              value: isSelected,
                              onChanged: (value) {
                                setState(() {
                                  if (value == true) {
                                    stats.add(stat);
                                  } else {
                                    stats.remove(stat);
                                  }
                                });
                              },
                              activeColor: Color(0xFF2F7FA6),
                              checkColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(7),
                              ),
                              title: Text(
                                stat,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                  color: Color(0xFF333333),
                                  letterSpacing: 0.3,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                          right: 25.r,
                          left: 25.r,
                          bottom: 15.r,
                        ),
                        child: Utils.primaryButton(
                          height: 40.h,
                          radius: 8,
                          onTap: () {},
                          context: context,
                          backgroundColor: AppColors.secondaryColor,
                          child: Text(
                            'Add Stats',
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w400,
                              color: AppColors.primaryColor,
                            ),
                          ),
                          textColor: AppColors.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (pStatsExpanded) ...[
                SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.only(
                          right: 25.r,
                          left: 25.r,
                          top: 25.r,
                          bottom: 10.r,
                        ),
                        child: ListView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: priorityList.length,
                          itemBuilder: (context, index) {
                            final stat = priorityList[index];
                            final isSelected = stats.contains(stat);

                            return Padding(
                              padding: EdgeInsets.symmetric(vertical: 4),
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    if (isSelected) {
                                      stats.remove(stat);
                                    } else {
                                      if (stats.length < 3) {
                                        stats.add(stat);
                                      } else {}
                                    }
                                  });
                                },
                                child: Row(
                                  children: [
                                    Text(
                                      stat,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w400,
                                        color: Color(0xFF333333),
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                                    Spacer(),
                                    Icon(
                                      isSelected ? Icons.star : Icons.star,
                                      color: isSelected
                                          ? Color(0xFFFFC107)
                                          : Color(0xFF898A8D).withAlpha(102),
                                      size: 22,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                          right: 25.r,
                          left: 25.r,
                          bottom: 15.r,
                        ),
                        child: Utils.primaryButton(
                          height: 40.h,
                          radius: 8,
                          onTap: () {
                            setState(() {
                              pStatsExpanded = !pStatsExpanded;
                              if (pStatsExpanded) {
                                sStatsExpanded = false;
                              }
                              //this will also clear the priority list after sending the priority data to the server..
                            });
                          },
                          context: context,
                          backgroundColor: Color(0xff2F7FA6).withAlpha(26),
                          child: Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '⭐ Key Metrics: ',
                                  style: TextStyle(
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.textColor,
                                  ),
                                ),
                                SizedBox(width: 4.w), // spacing
                                Text(
                                  '3',
                                  style: TextStyle(
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.textColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          textColor: AppColors.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              SportsStatsContainer(),

              SizedBox(height: 24),

              // Add Custom Stat Section
              Text(
                'Add Custom Stat',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF0A0A0A),
                ),
              ),
              SizedBox(height: 12),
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
                        SizedBox(width: 6),
                        Text(
                          'Add Custom Stat',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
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
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF1a1a1a),
                ),
              ),
              SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: TextField(
                  controller: notesController,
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
              SizedBox(height: 24),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: Utils.primaryButton(
                      height: 40.h,
                      onTap: () {
                        Get.back();
                        Get.dialog(
                          const PstatsResultDialog(),
                          barrierDismissible: true,
                        );
                      },
                      radius: 8,
                      context: context,
                      backgroundColor: Color(0xFFFFD700),
                      child: Text(
                        'Publish Stats',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textColor,
                        ),
                      ),
                      textColor: AppColors.primaryColor,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Utils.primaryButton(
                      height: 40.h,
                      onTap: () {},
                      radius: 8,
                      context: context,
                      backgroundColor: AppColors.secondaryColor,
                      child: Text(
                        'Save Draft',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryColor,
                        ),
                      ),
                      textColor: AppColors.primaryColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    notesController.dispose();
    super.dispose();
  }
}
