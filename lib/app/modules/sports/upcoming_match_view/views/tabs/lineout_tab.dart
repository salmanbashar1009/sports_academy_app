// lib/app/modules/sports/upcoming_match_view/views/tabs/lineout_tab.dart

import 'package:bikelog_strive_app/app/modules/sports/upcoming_match_view/views/widgets/lineout/player_lineup_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../shared_widgets/available_players_widget.dart';
import '../../../../../shared_widgets/reserve_card.dart';
import '../../controllers/lineout_controller.dart';
import '../../controllers/upcoming_match_view_controller.dart';
import '../widgets/lineout/add_reserve_player.dart';
import '../widgets/lineout/formation_model.dart';
import '../widgets/lineout/lineup_widgets.dart';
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

    controller.initializeFromMatchData(
      sport: matchController.sport.value,
      attendanceDetails: matchController.attendanceDetails,
      matchId: matchController.matchId.value,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      final formation = FormationFactory.getFormation(
        controller.getCurrentFormationCode(),
      );

      // Use lineupManager.unassignedPlayers (List<LineupPlayer>) instead of map
      // This ensures the player disappears from the list after assignment
      final unassigned = controller.lineupManager.unassignedPlayers;

      final canEdit = controller.isEditable.value;

      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 16.h),

              Center(
                child: Column(
                  children: [
                    Text(
                      'Available Players (${unassigned.length})',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      '${formation.formationName} Formation'
                          '${controller.savedFormationCode.isNotEmpty ? ' (Saved)' : ''}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.greyColor,
                      ),
                    ),
                    Text(
                      canEdit ? 'Drag players to field positions' : 'Lineup set by coach/admin',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: canEdit ? AppColors.greyColor : Colors.blueGrey,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 20.h),

              if (canEdit)
                UnassignedPlayersHorizontalList(
                  unassignedPlayers: unassigned,
                  height: 65.h,
                ),

              SizedBox(height: 16.h),

              LayoutBuilder(
                builder: (context, constraints) {
                  final positions = formation.getPositions(constraints.maxWidth);

                  return SportFieldWidget(
                    backgroundImagePath: controller.getPitchImagePath(),
                    positions: positions,
                    assignedPlayers: controller.assignedPlayers,
                    onPlayerAssigned: canEdit ? controller.lineupManager.assignPlayerToPosition : null,
                    onReserveSwapped: canEdit ? controller.lineupManager.swapReserveWithField : null,
                    playerWidgetBuilder: (receivedNumber, imageUrl, isHighlighted) {
                      // IMPORTANT FIX: We ignore the receivedNumber if it's wrong
                      // Instead, we rely on the fact that the widget builder should be called
                      // with correct player data from FieldPositionTarget.
                      // If the number is still wrong → the issue is inside FieldPositionTarget / SportFieldWidget
                      return PlayerWidget1(
                        number: receivedNumber, // ← should be player.number.toString() from the field slot
                        imageUrl: imageUrl,
                        isAsset: false,
                        isHighlighted: isHighlighted && canEdit,
                        isSlot: true,
                      );
                    },
                    height: 500.h,
                  );
                },
              ),

              SizedBox(height: 24.h),

              Center(
                child: Text(
                  'Reserve Bench',
                  style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
                ),
              ),
              SizedBox(height: 12.h),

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
                    onTap: canEdit
                        ? () {
                      if (player != null) {
                        controller.lineupManager.removePlayerFromReserve(index);
                      }
                      showDialog(
                        context: context,
                        builder: (_) => AddReservePlayerDialog(
                          lineupManager: controller.lineupManager,
                        ),
                      );
                    }
                        : (){},
                  );
                }),
              ),

              SizedBox(height: 32.h),

              if (canEdit)
                Obx(
                      () => LineupActionButtons(
                    isPublishing: controller.isPublishing.value,
                    onClear: controller.lineupManager.clearLineup,
                    onPublish: controller.isPublishing.value
                        ? () {}
                        : () async => await controller.publishLineup(),
                    confirmColor: AppColors.completedMatchInfoIcon,
                    clearColor: AppColors.primaryColor.withAlpha(50),
                    publishColor: AppColors.tertiaryColor,
                  ),
                ),

              SizedBox(height: 40.h),
            ],
          ),
        ),
      );
    });
  }
}