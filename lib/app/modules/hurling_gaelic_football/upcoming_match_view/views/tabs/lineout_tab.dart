// lineout_tab.dart - Refactored version

import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football/upcoming_match_view/views/widgets/lineout/lineup_manager.dart';
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football/upcoming_match_view/views/widgets/lineout/lineup_widgets.dart';
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football/upcoming_match_view/views/widgets/lineout/player_lineup_models.dart';
import 'package:bikelog_strive_app/app/shared_widgets/available_players_widget.dart';
import 'package:bikelog_strive_app/app/shared_widgets/reserve_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Import your reusable widgets (create these files based on the artifact above)
// import 'package:bikelog_strive_app/app/models/player_lineup_models.dart';
// import 'package:bikelog_strive_app/app/widgets/lineup_manager.dart';
// import 'package:bikelog_strive_app/app/widgets/lineup_widgets.dart';

class LineoutTab extends StatefulWidget {
  const LineoutTab({super.key});

  @override
  State<LineoutTab> createState() => _LineoutTabState();
}

class _LineoutTabState extends State<LineoutTab> {
  late LineupManager lineupManager;

  @override
  void initState() {
    super.initState();
    
    // Initialize lineup manager with football-specific configuration
    lineupManager = LineupManager(
      assignedPlayers: {
        1: null,
        2: null,
        3: null,
        4: null,
        5: null,
        6: null,
        7: null,
        8: null,
        9: null,
        10: null,
        11: null,
      },
      reservePlayers: [
        LineupPlayer(
          name: 'Alexi',
          number: 23,
          imageUrl: 'https://i.pravatar.cc/150?img=19',
        ),
        LineupPlayer(
          name: 'Alex',
          number: 20,
          imageUrl: 'https://i.pravatar.cc/150?img=20',
        ),
        LineupPlayer(
          name: 'Alex',
          number: 19,
          imageUrl: 'https://i.pravatar.cc/150?img=21',
        ),
      ],
      availablePlayers: [
        LineupPlayer(
          name: 'Alex',
          number: 9,
          imageUrl: 'https://i.pravatar.cc/150?img=1',
        ),
        LineupPlayer(
          name: 'Brian',
          number: 10,
          imageUrl: 'https://i.pravatar.cc/150?img=2',
        ),
        LineupPlayer(
          name: 'Carlos',
          number: 11,
          imageUrl: 'https://i.pravatar.cc/150?img=3',
        ),
        LineupPlayer(
          name: 'Diana',
          number: 6,
          imageUrl: 'https://i.pravatar.cc/150?img=4',
        ),
        LineupPlayer(
          name: 'Ethan',
          number: 7,
          imageUrl: 'https://i.pravatar.cc/150?img=5',
        ),
        LineupPlayer(
          name: 'Fatima',
          number: 8,
          imageUrl: 'https://i.pravatar.cc/150?img=6',
        ),
        LineupPlayer(
          name: 'Gabriel',
          number: 2,
          imageUrl: 'https://i.pravatar.cc/150?img=7',
        ),
        LineupPlayer(
          name: 'Hannah',
          number: 3,
          imageUrl: 'https://i.pravatar.cc/150?img=8',
        ),
        LineupPlayer(
          name: 'Ivan',
          number: 4,
          imageUrl: 'https://i.pravatar.cc/150?img=9',
        ),
        LineupPlayer(
          name: 'Ivan2',
          number: 1,
          imageUrl: 'https://i.pravatar.cc/150?img=12',
        ),
        LineupPlayer(
          name: 'Jasmine',
          number: 5,
          imageUrl: 'https://i.pravatar.cc/150?img=10',
        ),
      ],
      positionNames: {
        1: 'GK (Goalkeeper)',
        2: 'LB (Left Back)',
        3: 'CB (Center Back)',
        4: 'CB (Center Back)',
        5: 'RB (Right Back)',
        6: 'LM (Left Midfield)',
        7: 'DM (Defensive Midfield)',
        8: 'RM (Right Midfield)',
        9: 'LW (Left Wing)',
        10: 'ST (Striker)',
        11: 'RW (Right Wing)',
      },
    );

    // Listen to changes
    lineupManager.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    lineupManager.dispose();
    super.dispose();
  }

  // Football field positions configuration
  List<PositionConfig> _getFootballPositions(double fieldWidth) {
    final centerX = fieldWidth / 2 - 25.w;
    return [
      // Goalkeeper (1) - Centered
      PositionConfig(
        positionNumber: 1,
        positionName: 'GK',
        top: 20.h,
        left: centerX,
      ),
      // Defense Line (4 players)
      PositionConfig(
        positionNumber: 2,
        positionName: 'LB',
        top: 90.h,
        left: 30.w,
      ),
      PositionConfig(
        positionNumber: 3,
        positionName: 'CB',
        top: 100.h,
        left: 100.w,
      ),
      PositionConfig(
        positionNumber: 4,
        positionName: 'CB',
        top: 100.h,
        left: fieldWidth - 150.w,
      ),
      PositionConfig(
        positionNumber: 5,
        positionName: 'RB',
        top: 90.h,
        left: fieldWidth - 80.w,
      ),
      // Midfield Line (3 players)
      PositionConfig(
        positionNumber: 6,
        positionName: 'LM',
        top: 200.h,
        left: 30.w,
      ),
      PositionConfig(
        positionNumber: 7,
        positionName: 'DM',
        top: 225.h,
        left: centerX,
      ),
      PositionConfig(
        positionNumber: 8,
        positionName: 'RM',
        top: 200.h,
        left: fieldWidth - 80.w,
      ),
      // Forward/Striker Line (3 players)
      PositionConfig(
        positionNumber: 9,
        positionName: 'LW',
        top: 320.h,
        left: 30.w,
      ),
      PositionConfig(
        positionNumber: 10,
        positionName: 'ST',
        top: 350.h,
        left: centerX,
      ),
      PositionConfig(
        positionNumber: 11,
        positionName: 'RW',
        top: 320.h,
        left: fieldWidth - 80.w,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Center(
            child: Column(
              children: [
                Text(
                  'Available Players',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  'Drag to field positions',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: AppColors.greyColor),
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),

          // Available Players List (Reusable Widget)
          AvailablePlayersList(
            players: lineupManager.unassignedPlayers,
            height: 100.h,
          ),

          SizedBox(height: 20),

          // Sport Field (Reusable Widget)
          LayoutBuilder(
            builder: (context, constraints) {
              return SportFieldWidget(
                backgroundImagePath: 'assets/game_pitch/gaa_football.png',
                positions: _getFootballPositions(constraints.maxWidth),
                assignedPlayers: lineupManager.assignedPlayers,
                onPlayerAssigned: lineupManager.assignPlayerToPosition,
                onReserveSwapped: lineupManager.swapReserveWithField,
                playerWidgetBuilder: (number, imageUrl, isHighlighted) {
                  return PlayerWidget1(
                    number: number,
                    imageUrl: imageUrl,
                    isAsset: false,
                    isHighlighted: isHighlighted,
                  );
                },
                height: 500.h,
              );
            },
          ),

          SizedBox(height: 20),

          // Reserve Bench Header
          Center(
            child: Text(
              'Reserve Bench\'s',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(height: 10),

          // Reserve Bench (Reusable Widgets)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: 10.w,
            children: List.generate(3, (index) {
              return ReserveBenchTarget(
                index: index,
                player: lineupManager.reservePlayers[index],
                onPlayerAssigned: lineupManager.assignPlayerToReserve,
                onPlayerRemoved: lineupManager.removePlayerFromReserve,
                reserveCardBuilder: (player, isHighlighted, onTap) {
                  return ReserveCard(
                    player: player,
                    isHighlighted: isHighlighted,
                    onTap: onTap,
                  );
                },
              );
            }),
          ),

          SizedBox(height: 20.h),

          // Action Buttons (Reusable Widget)
          LineupActionButtons(
            onConfirm: () {
              debugPrint('Assigned players: ${lineupManager.assignedPlayers}');
              debugPrint('Reserve players: ${lineupManager.reservePlayers}');
            },
            onClear: lineupManager.clearLineup,
            onPublish: () {
              final report = lineupManager.getLineupReport();
              debugPrint(report);
            },
            confirmColor: AppColors.completedMatchInfoIcon,
            clearColor: AppColors.primaryColor,
            publishColor: AppColors.tertiaryColor,
            
          ),

          SizedBox(height: 20.h),

          // Footer Text
          Center(
            child: Text(
              "Drag attending players to jersey slots. Only attending players shown.",
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.greyColor, fontSize: 16.sp),
            ),
          ),
        ],
      ),
    );
  }
}
