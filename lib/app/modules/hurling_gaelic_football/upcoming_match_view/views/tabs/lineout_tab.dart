// lineout_tab_refactored.dart - Simplified version using Get.find()
// ignore_for_file: unused_label

import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football/upcoming_match_view/controllers/lineout_controller.dart';
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football/upcoming_match_view/views/widgets/lineout/add_reserve_player.dart';
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football/upcoming_match_view/views/widgets/lineout/formation_model.dart';
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football/upcoming_match_view/views/widgets/lineout/lineup_manager.dart';
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football/upcoming_match_view/views/widgets/lineout/lineup_widgets.dart';
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football/upcoming_match_view/views/widgets/lineout/player_lineup_models.dart';
import 'package:bikelog_strive_app/app/shared_widgets/available_players_widget.dart';
import 'package:bikelog_strive_app/app/shared_widgets/reserve_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'dart:async';

class LineoutTab extends StatefulWidget {
  const LineoutTab({super.key});

  @override
  State<LineoutTab> createState() => _LineoutTabState();
}

class _LineoutTabState extends State<LineoutTab> {
  late LineupManager lineupManager;
  late SoccerFormation currentFormation;
  String selectedFormationCode = 'FORMATION_433';
  late LineoutController controller;
  late StreamSubscription<String> formationSubscription;

  @override
  void initState() {
    super.initState();

    // Get the controller FIRST
    controller = Get.find<LineoutController>();

    // Initialize with controller's current formation value
    final initialFormationCode = _getFormationCodeFromDisplay(
      controller.selectedFormationType.value,
    );
    selectedFormationCode = initialFormationCode.isNotEmpty
        ? initialFormationCode
        : 'FORMATION_433';

    currentFormation = FormationFactory.getFormation(selectedFormationCode);

    // Initialize lineup manager
    _initializeLineupManager();

    // Listen to changes - NOW the controller is initialized
    lineupManager.addListener(() {
      setState(() {});
    });

    // Listen to controller formation changes
    formationSubscription = controller.selectedFormationType.listen((
      formationType,
    ) {
      if (mounted) {
        _handleFormationChange(formationType);
      }
    });
  }

  final Map<String, String> pitchImages = {
    'australian_football': 'assets/game_pitch/austraillian_football.png',
    'gaa_football': 'assets/game_pitch/gaa_football.png',
    'rugby': 'assets/game_pitch/rugby.png',
    'soccer': 'assets/game_pitch/soccer.png',
  };

  String selectedSport = 'australian_football'; // Temporary selected sport

  void _initializeLineupManager() {
    final positionCount = currentFormation.playerCount;

    lineupManager = LineupManager(
      assignedPlayers: {for (int i = 1; i <= positionCount; i++) i: null},
      reservePlayers: [null, null, null],
      availablePlayers: [
        LineupPlayer(
          name: 'Alex',
          number: 9,
          imageUrl: 'https://i.pravatar.cc/150? img=1',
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
        LineupPlayer(
          name: 'Alexa',
          number: 23,
          imageUrl: 'https://i.pravatar.cc/150?img=19',
        ),
        LineupPlayer(
          name: 'Lima',
          number: 20,
          imageUrl: 'https://i.pravatar.cc/150?img=20',
        ),
        LineupPlayer(
          name: 'Rose',
          number: 19,
          imageUrl: 'https://i.pravatar.cc/150?img=21',
        ),
        LineupPlayer(
          name: 'Misa',
          number: 25,
          imageUrl: 'https://i.pravatar.cc/150?img=24',
        ),
      ],
      positionNames: currentFormation.positionNames,
    );
  }

  void _changeFormation(String formationCode) {
    setState(() {
      selectedFormationCode = formationCode;
      currentFormation = FormationFactory.getFormation(formationCode);

      // Reinitialize lineup manager with new formation
      lineupManager.dispose();
      _initializeLineupManager();

      lineupManager.addListener(() {
        setState(() {});
      });
    });
  }

  /// Handle formation change from controller
  void _handleFormationChange(String formationDisplay) {
    // Map display name to formation code
    final formationCode = _getFormationCodeFromDisplay(formationDisplay);
    if (formationCode.isNotEmpty) {
      _changeFormation(formationCode);
    }
  }

  /// Convert display name (e.g., '4-3-3') to formation code (e.g., 'FORMATION_433')
  String _getFormationCodeFromDisplay(String displayName) {
    switch (displayName.trim()) {
      case '4-3-3':
        return 'FORMATION_433';
      case '4-2-3-1':
        return 'FORMATION_4231';
      case '3-5-2':
        return 'FORMATION_352';
      case '4-4-2':
        return 'FORMATION_442';
      case '3-3-2-3-3': // ADDED: This case was missing
        return 'FORMATION_GAA_33233';
      case '4-2-2-3-3':
        return 'FORMATION_GAA_42233';
      case '3-4-2-3-2':
        return 'FORMATION_GAA_34232';
      case 'rugby':
        return 'FORMATION_RUGBY_STANDARD';
      case 'AFL':
        return 'FORMATION_AFL';
      default:
        return '';
    }
  }

  @override
  void dispose() {
    formationSubscription.cancel();
    lineupManager.dispose();
    super.dispose();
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
                  '${currentFormation.formationName} Formation',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: AppColors.greyColor),
                ),
                Text(
                  'Drag to field positions',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: AppColors.greyColor),
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),

          // Available Players List
          AvailablePlayersList(
            players: lineupManager.unassignedPlayers,
            height: 80.h,
          ),
          SizedBox(height: 10.h),

          // Sport Field with Current Formation
          LayoutBuilder(
            builder: (context, constraints) {
              final positions = currentFormation.getPositions(
                constraints.maxWidth,
              );

              return SportFieldWidget(
                backgroundImagePath: pitchImages[selectedSport]!,
                positions: positions,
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

          // Reserve Bench
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10.w,
            runSpacing: 10.h,
            children: List.generate(3, (index) {
              final player = index < lineupManager.reservePlayers.length
                  ? lineupManager.reservePlayers[index]
                  : null;
              return ReserveCard(
                player: player,
                isHighlighted: false,
                onTap: () {
                  if (player != null) {
                    lineupManager.removePlayerFromReserve(index);
                  }

                  showDialog(
                    context: context,
                    builder: (context) =>
                        AddReservePlayerDialog(lineupManager: lineupManager),
                  );
                },
              );
            }),
          ),

          SizedBox(height: 10.h),

          // Action Buttons
          LineupActionButtons(
            onConfirm: () {
              debugPrint('Formation: ${currentFormation.formationName}');
              debugPrint('Assigned players: ${lineupManager.assignedPlayers}');
              debugPrint('Reserve players: ${lineupManager.reservePlayers}');
            },
            onClear: lineupManager.clearLineup,
            onPublish: () {
              final report = lineupManager.getLineupReport();
              debugPrint(
                '$report\nFormation: ${currentFormation.formationName}',
              );
            },
            confirmColor: AppColors.completedMatchInfoIcon,
            clearColor: AppColors.primaryColor,
            publishColor: AppColors.tertiaryColor,
          ),

          SizedBox(height: 20.h),

          // Footer Text
          Center(
            child: Text(
              "Drag attending players to jersey slots.  Only attending players shown.",
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.greyColor, fontSize: 16.sp),
            ),
          ),
        ],
      ),
    );
  }
}
