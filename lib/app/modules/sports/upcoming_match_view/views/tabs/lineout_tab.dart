// ignore_for_file: unused_label

// lib/app/modules/sports/upcoming_match_view/views/tabs/lineout_tab.dart

import 'dart:convert';

import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/sports/upcoming_match_view/controllers/lineout_controller.dart';
import 'package:bikelog_strive_app/app/modules/sports/upcoming_match_view/controllers/upcoming_match_view_controller.dart';
import 'package:bikelog_strive_app/app/modules/sports/upcoming_match_view/views/widgets/lineout/add_reserve_player.dart';
import 'package:bikelog_strive_app/app/modules/sports/upcoming_match_view/views/widgets/lineout/formation_model.dart';
import 'package:bikelog_strive_app/app/modules/sports/upcoming_match_view/views/widgets/lineout/lineup_widgets.dart';
import 'package:bikelog_strive_app/app/shared_widgets/available_players_widget.dart';
import 'package:bikelog_strive_app/app/shared_widgets/reserve_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../widgets/unassigned_players_horizontal_list.dart';

class LineoutTab extends StatefulWidget {
  const LineoutTab({super.key});

  @override
  State<LineoutTab> createState() => _LineoutTabState();
}

class _LineoutTabState extends State<LineoutTab> {
  late final LineoutController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<LineoutController>();

    final matchController = Get.find<UpcomingMatchViewController>();

    // Initialize once with match data
    controller.initializeFromMatchData(
      sport: matchController.sport.value,
      attendanceDetails: matchController.attendanceDetails,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final formation = FormationFactory.getFormation(
        controller.getCurrentFormationCode(),
      );

      // IMPORTANT: We now use LineupManager's unassignedPlayers getter (reactive)
      final unassigned = controller.lineupManager.unassignedPlayers;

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
                    'Available Players (${unassigned.length})',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    '${formation.formationName} Formation',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: AppColors.greyColor),
                  ),
                  Text(
                    'Drag players to field positions',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: AppColors.greyColor),
                  ),
                ],
              ),
            ),
            SizedBox(height: 12.h),

            // ← NEW: Unassigned players list (horizontal scroll)
            UnassignedPlayersHorizontalList(
              unassignedPlayers: unassigned,
              height: 90.h,
            ),

            SizedBox(height: 16.h),

            // Field
            LayoutBuilder(
              builder: (context, constraints) {
                final positions = formation.getPositions(constraints.maxWidth);

                return SportFieldWidget(
                  backgroundImagePath: controller.getPitchImagePath(),
                  positions: positions,
                  assignedPlayers: controller.assignedPlayers, // ← keep using map
                  onPlayerAssigned: controller.lineupManager.assignPlayerToPosition,
                  onReserveSwapped: controller.lineupManager.swapReserveWithField,
                  playerWidgetBuilder: (number, imageUrl, isHighlighted) {
                    return PlayerWidget1(
                      number: number,
                      imageUrl: imageUrl,
                      isAsset: false,
                      isHighlighted: isHighlighted,
                      isSlot: true,
                    );
                  },
                  height: 500.h,
                );
              },
            ),

            const SizedBox(height: 20),

            // Reserve Bench
            const Center(
              child: Text(
                'Reserve Bench',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 10),

            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10.w,
              runSpacing: 10.h,
              children: List.generate(3, (index) {
                final player = index < controller.reservePlayers.length
                    ? controller.reservePlayers[index]
                    : null;

                return ReserveCard(
                  player: player,
                  isHighlighted: false,
                  onTap: () {
                    if (player != null) {
                      controller.lineupManager.removePlayerFromReserve(index);
                    }
                    showDialog(
                      context: context,
                      builder: (_) => AddReservePlayerDialog(lineupManager: controller.lineupManager),
                    );
                  },
                );
              }),
            ),

            SizedBox(height: 10.h),

            // Action Buttons
            LineupActionButtons(
              // onConfirm: () {
              //   debugPrint('Formation: ${formation.formationName}');
              //   debugPrint('Assigned: ${controller.assignedPlayers}');
              //   debugPrint('Reserves: ${controller.reservePlayers}');
              // },
              onClear: controller.lineupManager.clearLineup,
              onPublish: () {
                final report = controller.lineupManager.getLineupReport();
                debugPrint('$report\nFormation: ${formation.formationName}');

                final lineupData = controller.getLineupForApi();
                debugPrint('Publishing lineup: ${jsonEncode(lineupData)}');
              },
              confirmColor: AppColors.completedMatchInfoIcon,
              clearColor: AppColors.primaryColor.withAlpha(50),
              publishColor: AppColors.tertiaryColor,
            ),

             SizedBox(height: 20.h),

            // Center(
            //   child: Text(
            //     "Drag attending players to jersey slots. Only attending players shown.",
            //     textAlign: TextAlign.center,
            //     style: TextStyle(color: AppColors.greyColor, fontSize: 16.sp),
            //   ),
            // ),
          ],
        ),
      );
    });
  }
}

// class LineoutTab extends StatefulWidget {
//   const LineoutTab({super.key});
//
//   @override
//   State<LineoutTab> createState() => _LineoutTabState();
// }
// class _LineoutTabState extends State<LineoutTab> {
//   late LineoutController controller;
//
//   @override
//   void initState() {
//     super.initState();
//     controller = Get.find<LineoutController>();
//
//     final matchController = Get.find<UpcomingMatchViewController>();
//
//     // One-time initialization from match data
//     controller.initializeFromMatchData(
//       sport: matchController.sport.value,
//       attendanceDetails: matchController.attendanceDetails,
//     );
//
//     // Listen to formation changes from controller
//     controller.selectedFormationType.listen((_) {
//       if (mounted) setState(() {});
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Obx(() {
//       final formation = FormationFactory.getFormation(
//         controller.getCurrentFormationCode(),
//       );
//
//       return Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 20.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Header
//             Center(
//               child: controller.lineupManager.availablePlayers.isNotEmpty ? Column(
//                 children: [
//                   Text('Available Players', style: Theme.of(context).textTheme.titleMedium),
//                   Text(
//                     '${formation.formationName} Formation',
//                     style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.greyColor),
//                   ),
//                   Text(
//                     'Drag to field positions',
//                     style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.greyColor),
//                   ),
//                 ],
//               ) : Text('No Players Available', style: Theme.of(context).textTheme.titleMedium),
//             ),
//             SizedBox(height: 10.h),
//
//             // Available Players
//             controller.lineupManager.availablePlayers.isNotEmpty ? AvailablePlayersList(
//               players: controller.lineupManager.availablePlayers,
//               height: 80.h,
//             ) : SizedBox.shrink(),
//             SizedBox(height: 10.h),
//
//             // Field
//             LayoutBuilder(
//               builder: (context, constraints) {
//                 final positions = formation.getPositions(constraints.maxWidth);
//
//                 return SportFieldWidget(
//                   backgroundImagePath: controller.getPitchImagePath(),
//                   positions: positions,
//                   assignedPlayers: controller.assignedPlayers,
//                   onPlayerAssigned: controller.lineupManager.assignPlayerToPosition,
//                   onReserveSwapped: controller.lineupManager.swapReserveWithField,
//                   playerWidgetBuilder: (number, imageUrl, isHighlighted) {
//                     return PlayerWidget1(
//                       number: number,
//                       imageUrl: imageUrl,
//                       isAsset: false,
//                       isHighlighted: isHighlighted,
//                     );
//                   },
//                   height: 500.h,
//                 );
//               },
//             ),
//
//             SizedBox(height: 20),
//
//             // Reserve Bench
//             Center(
//               child: Text(
//                 'Reserve Bench',
//                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//               ),
//             ),
//             SizedBox(height: 10),
//
//             Wrap(
//               alignment: WrapAlignment.center,
//               spacing: 10.w,
//               runSpacing: 10.h,
//               children: List.generate(3, (index) {
//                 final player = index < controller.reservePlayers.length
//                     ? controller.reservePlayers[index]
//                     : null;
//
//                 return ReserveCard(
//                   player: player,
//                   isHighlighted: false,
//                   onTap: () {
//                     if (player != null) {
//                       controller.lineupManager.removePlayerFromReserve(index);
//                     }
//                     showDialog(
//                       context: context,
//                       builder: (_) => AddReservePlayerDialog(lineupManager: controller.lineupManager),
//                     );
//                   },
//                 );
//               }),
//             ),
//
//             SizedBox(height: 10.h),
//
//             // Action Buttons
//             LineupActionButtons(
//               onConfirm: () {
//                 debugPrint('Formation: ${formation.formationName}');
//                 debugPrint('Assigned: ${controller.assignedPlayers}');
//                 debugPrint('Reserves: ${controller.reservePlayers}');
//               },
//               onClear: controller.lineupManager.clearLineup,
//               onPublish: () {
//                 final report = controller.lineupManager.getLineupReport();
//                 debugPrint('$report\nFormation: ${formation.formationName}');
//               },
//               confirmColor: AppColors.completedMatchInfoIcon,
//               clearColor: AppColors.primaryColor,
//               publishColor: AppColors.tertiaryColor,
//             ),
//
//             SizedBox(height: 20.h),
//
//             Center(
//               child: Text(
//                 "Drag attending players to jersey slots. Only attending players shown.",
//                 textAlign: TextAlign.center,
//                 style: TextStyle(color: AppColors.greyColor, fontSize: 16.sp),
//               ),
//             ),
//           ],
//         ),
//       );
//     });
//   }
// }

// class _LineoutTabState extends State<LineoutTab> {
//   late LineupManager lineupManager;
//   late SoccerFormation currentFormation;
//   String selectedFormationCode = 'FORMATION_433';
//   late LineoutController controller;
//   late StreamSubscription<String> formationSubscription;
//
//   @override
//   void initState() {
//     super.initState();
//
//     // Get both controllers
//     controller = Get.find<LineoutController>();
//     final matchController = Get.find<UpcomingMatchViewController>();
//
//     // Initialize with controller's current formation value
//     final initialFormationCode = _getFormationCodeFromDisplay(
//       controller.selectedFormationType.value,
//     );
//     selectedFormationCode = initialFormationCode.isNotEmpty
//         ? initialFormationCode
//         : 'FORMATION_433';
//
//     currentFormation = FormationFactory.getFormation(selectedFormationCode);
//
//     // Get sport from match data
//     selectedSport = _mapSportToKey(matchController.sport.value);
//
//     // Get available players from attendance details (attending players only)
//     final availablePlayers = _getAvailablePlayersFromAttendance(
//       matchController.attendanceDetails,
//     );
//
//     // Initialize lineup manager with players from API
//     _initializeLineupManager(availablePlayers);
//
//     // Listen to changes
//     lineupManager.addListener(() {
//       setState(() {});
//     });
//
//     // Listen to controller formation changes
//     formationSubscription = controller.selectedFormationType.listen((
//       formationType,
//     ) {
//       if (mounted) {
//         _handleFormationChange(formationType);
//       }
//     });
//   }
//
//   /// Map sport type from API to pitch image key
//   String _mapSportToKey(String sport) {
//     switch (sport.toLowerCase().trim()) {
//       case 'soccer':
//       case 'football':
//         return 'soccer';
//       case 'rugby':
//         return 'rugby';
//       case 'afl':
//       case 'australian_football':
//         return 'australian_football';
//       case 'gaa':
//       case 'gaa_football':
//         return 'gaa_football';
//       default:
//         return 'soccer'; // Default fallback
//     }
//   }
//
//   /// Get available players from attendance details (only confirmed players)
//   List<LineupPlayer> _getAvailablePlayersFromAttendance(
//     List<Map<String, dynamic>> attendanceDetails,
//   ) {
//     // Filter to show ONLY attending players (isAttending == true)
//     final attendingPlayers = attendanceDetails
//         .where((attendance) => attendance['isAttending'] == true)
//         .toList();
//
//     debugPrint(
//       '👥 Lineup: Showing ${attendingPlayers.length} attending players out of ${attendanceDetails.length} total',
//     );
//
//     return attendingPlayers.map((attendance) {
//       final firstName = attendance['firstName'] ?? '';
//       final lastName = attendance['lastName'] ?? '';
//       final playerName = '$firstName ${lastName.isNotEmpty ? lastName : ''}'
//           .trim();
//
//       return LineupPlayer(
//         name: playerName.isNotEmpty ? playerName : 'Player',
//         number: 0, // Default number - can be updated
//         imageUrl:
//             'https://i.pravatar.cc/150?img=${attendance['playerId'].hashCode % 32}',
//       );
//     }).toList();
//   }
//
//   final Map<String, String> pitchImages = {
//     'australian_football': 'assets/game_pitch/austraillian_football.png',
//     'gaa_football': 'assets/game_pitch/gaa_football.png',
//     'rugby': 'assets/game_pitch/rugby.png',
//     'soccer': 'assets/game_pitch/soccer.png',
//   };
//
//   late String selectedSport; // Will be set from match data in initState
//
//   void _initializeLineupManager(List<LineupPlayer> availablePlayers) {
//     final positionCount = currentFormation.playerCount;
//
//     lineupManager = LineupManager(
//       assignedPlayers: {for (int i = 1; i <= positionCount; i++) i: null},
//       reservePlayers: [null, null, null],
//       availablePlayers: availablePlayers,
//       positionNames: currentFormation.positionNames,
//     );
//   }
//
//   void _changeFormation(String formationCode) {
//     setState(() {
//       selectedFormationCode = formationCode;
//       currentFormation = FormationFactory.getFormation(formationCode);
//
//       // Get current available players
//       final matchController = Get.find<UpcomingMatchViewController>();
//       final availablePlayers = _getAvailablePlayersFromAttendance(
//         matchController.attendanceDetails,
//       );
//
//       // Reinitialize lineup manager with new formation
//       lineupManager.dispose();
//       _initializeLineupManager(availablePlayers);
//
//       lineupManager.addListener(() {
//         setState(() {});
//       });
//     });
//   }
//
//   /// Handle formation change from controller
//   void _handleFormationChange(String formationDisplay) {
//     // Map display name to formation code
//     final formationCode = _getFormationCodeFromDisplay(formationDisplay);
//     if (formationCode.isNotEmpty) {
//       _changeFormation(formationCode);
//     }
//   }
//
//   /// Convert display name (e.g., '4-3-3') to formation code (e.g., 'FORMATION_433')
//   String _getFormationCodeFromDisplay(String displayName) {
//     switch (displayName.trim()) {
//       case '4-3-3':
//         return 'FORMATION_433';
//       case '4-2-3-1':
//         return 'FORMATION_4231';
//       case '3-5-2':
//         return 'FORMATION_352';
//       case '4-4-2':
//         return 'FORMATION_442';
//       case '3-3-2-3-3': // ADDED: This case was missing
//         return 'FORMATION_GAA_33233';
//       case '4-2-2-3-3':
//         return 'FORMATION_GAA_42233';
//       case '3-4-2-3-2':
//         return 'FORMATION_GAA_34232';
//       case 'rugby':
//         return 'FORMATION_RUGBY_STANDARD';
//       case 'AFL':
//         return 'FORMATION_AFL';
//       default:
//         return '';
//     }
//   }
//
//   @override
//   void dispose() {
//     formationSubscription.cancel();
//     lineupManager.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 20.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Header
//           Center(
//             child: Column(
//               children: [
//                 Text(
//                   'Available Players',
//                   style: Theme.of(context).textTheme.titleMedium,
//                 ),
//                 Text(
//                   '${currentFormation.formationName} Formation',
//                   style: Theme.of(
//                     context,
//                   ).textTheme.bodyMedium?.copyWith(color: AppColors.greyColor),
//                 ),
//                 Text(
//                   'Drag to field positions',
//                   style: Theme.of(
//                     context,
//                   ).textTheme.bodyMedium?.copyWith(color: AppColors.greyColor),
//                 ),
//               ],
//             ),
//           ),
//           SizedBox(height: 10.h),
//
//           // Available Players List
//           AvailablePlayersList(
//             players: lineupManager.unassignedPlayers,
//             height: 80.h,
//           ),
//           SizedBox(height: 10.h),
//
//           // Sport Field with Current Formation
//           LayoutBuilder(
//             builder: (context, constraints) {
//               final positions = currentFormation.getPositions(
//                 constraints.maxWidth,
//               );
//
//               return SportFieldWidget(
//                 backgroundImagePath: pitchImages[selectedSport]!,
//                 positions: positions,
//                 assignedPlayers: lineupManager.assignedPlayers,
//                 onPlayerAssigned: lineupManager.assignPlayerToPosition,
//                 onReserveSwapped: lineupManager.swapReserveWithField,
//                 playerWidgetBuilder: (number, imageUrl, isHighlighted) {
//                   return PlayerWidget1(
//                     number: number,
//                     imageUrl: imageUrl,
//                     isAsset: false,
//                     isHighlighted: isHighlighted,
//                   );
//                 },
//                 height: 500.h,
//               );
//             },
//           ),
//
//           SizedBox(height: 20),
//
//           // Reserve Bench Header
//           Center(
//             child: Text(
//               'Reserve Bench\'s',
//               textAlign: TextAlign.center,
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//           ),
//           SizedBox(height: 10),
//
//           // Reserve Bench
//           Wrap(
//             alignment: WrapAlignment.center,
//             spacing: 10.w,
//             runSpacing: 10.h,
//             children: List.generate(3, (index) {
//               final player = index < lineupManager.reservePlayers.length
//                   ? lineupManager.reservePlayers[index]
//                   : null;
//               return ReserveCard(
//                 player: player,
//                 isHighlighted: false,
//                 onTap: () {
//                   if (player != null) {
//                     lineupManager.removePlayerFromReserve(index);
//                   }
//
//                   showDialog(
//                     context: context,
//                     builder: (context) =>
//                         AddReservePlayerDialog(lineupManager: lineupManager),
//                   );
//                 },
//               );
//             }),
//           ),
//
//           SizedBox(height: 10.h),
//
//           // Action Buttons
//           LineupActionButtons(
//             onConfirm: () {
//               debugPrint('Formation: ${currentFormation.formationName}');
//               debugPrint('Assigned players: ${lineupManager.assignedPlayers}');
//               debugPrint('Reserve players: ${lineupManager.reservePlayers}');
//             },
//             onClear: lineupManager.clearLineup,
//             onPublish: () {
//               final report = lineupManager.getLineupReport();
//               debugPrint(
//                 '$report\nFormation: ${currentFormation.formationName}',
//               );
//             },
//             confirmColor: AppColors.completedMatchInfoIcon,
//             clearColor: AppColors.primaryColor,
//             publishColor: AppColors.tertiaryColor,
//           ),
//
//           SizedBox(height: 20.h),
//
//           // Footer Text
//           Center(
//             child: Text(
//               "Drag attending players to jersey slots.  Only attending players shown.",
//               textAlign: TextAlign.center,
//               style: TextStyle(color: AppColors.greyColor, fontSize: 16.sp),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
