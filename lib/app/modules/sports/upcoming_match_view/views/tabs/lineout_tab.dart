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
            Obx(()=>LineupActionButtons(
              // onConfirm: () {
              //   debugPrint('Formation: ${formation.formationName}');
              //   debugPrint('Assigned: ${controller.assignedPlayers}');
              //   debugPrint('Reserves: ${controller.reservePlayers}');
              // },
              isPublishing: controller.isPublishing.value,
              onClear: controller.lineupManager.clearLineup,
              onPublish: controller.isPublishing.value == true ? (){} : ()async{
                  await controller.publishLineup();
                  // controller.lineupManager.clearLineup();
              },
              confirmColor: AppColors.completedMatchInfoIcon,
              clearColor: AppColors.primaryColor.withAlpha(50),
              publishColor: AppColors.tertiaryColor,
            ),),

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


