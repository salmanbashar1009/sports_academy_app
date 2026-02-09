// lib/app/modules/sports/upcoming_match_view/views/tabs/lineout_tab.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:sticky_headers/sticky_headers.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../shared_widgets/available_players_widget.dart';
import '../../controllers/lineout_controller.dart';
import '../../controllers/upcoming_match_view_controller.dart';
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
  final upcomingMatchController = Get.find<UpcomingMatchViewController>();

  @override
  void initState() {
    super.initState();
    controller = Get.find<LineoutController>();

    final matchController = Get.find<UpcomingMatchViewController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.initializeFromMatchData(
        sport: matchController.sport.value,
        attendanceDetails: matchController.attendanceDetails,
        matchId: matchController.matchId.value,
      );
    });
  }

  void _onFieldDrop(int targetPosition, DragData data) {
    final player = data.player;

    switch (data.sourceType) {
      case DragSourceType.unassigned:
        controller.movePlayerToPosition(
          player,
          targetPosition,
          isReserve: false,
        );
        break;

      case DragSourceType.field:
        final sourcePos = data.fieldPosition!;
        if (sourcePos == targetPosition) return;

        final targetPlayer = controller.assignedPlayers[targetPosition];

        if (targetPlayer == null) {
          controller.movePlayerToPosition(
            player,
            targetPosition,
            isReserve: false,
          );
        } else {
          controller.swapPlayers(player, targetPlayer);
        }
        break;

      case DragSourceType.reserve:
        final targetPlayer = controller.assignedPlayers[targetPosition];

        if (targetPlayer == null) {
          controller.movePlayerToPosition(
            player,
            targetPosition,
            isReserve: false,
          );
        } else {
          controller.swapPlayers(player, targetPlayer);
        }
        break;
    }
  }

  void _onReserveDrop(int targetReserveIndex, DragData data) {
    final player = data.player;

    switch (data.sourceType) {
      case DragSourceType.unassigned:
        controller.movePlayerToPosition(
          player,
          0, // dummy position - not used when isReserve=true
          isReserve: true,
          reserveIndex: targetReserveIndex,
        );
        break;

      case DragSourceType.field:
        final targetPlayer = controller.reservePlayers[targetReserveIndex];

        if (targetPlayer == null) {
          controller.movePlayerToPosition(
            player,
            0,
            isReserve: true,
            reserveIndex: targetReserveIndex,
          );
        } else {
          controller.swapPlayers(player, targetPlayer);
        }
        break;

      case DragSourceType.reserve:
        final sourceIdx = data.reserveIndex!;
        if (sourceIdx == targetReserveIndex) return;

        final targetPlayer = controller.reservePlayers[targetReserveIndex];

        if (targetPlayer == null) {
          controller.movePlayerToPosition(
            player,
            0,
            isReserve: true,
            reserveIndex: targetReserveIndex,
          );
        } else {
          controller.swapPlayers(player, targetPlayer);
        }
        break;
    }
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

      final unassigned = controller.unassignedPlayers;
      final canEdit = controller.isEditable.value;

      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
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
                        '${controller.savedFormationCode.value.isNotEmpty ? ' (Saved)' : ''}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.greyColor,
                    ),
                  ),
                  Text(
                    canEdit
                        ? 'Drag players to field positions'
                        : 'Lineup set by coach/admin',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: canEdit ? AppColors.greyColor : Colors.blueGrey,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 10.h),

            if (canEdit)
              StickyHeader(
                header: Container(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  padding: const EdgeInsets.only(bottom: 8),
                  child: UnassignedPlayersHorizontalList(
                    unassignedPlayers: unassigned,
                  ),
                ),
                content: _buildMainContent(formation, canEdit),
              )
            else
              _buildMainContent(formation, canEdit),

            SizedBox(height: 16.h),
          ],
        ),
      );
    });
  }

  Widget _buildMainContent(SoccerFormation formation, bool canEdit) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 16.h),
        LayoutBuilder(
          builder: (context, constraints) {
            final positions = formation.getPositions(constraints.maxWidth);

            return SportFieldWidget(
              backgroundImagePath: controller.getPitchImagePath(),
              positions: positions,
              assignedPlayers: controller.assignedPlayers,
              onFieldDrop: canEdit ? _onFieldDrop : null,
              playerWidgetBuilder: (receivedNumber, imageUrl, isHighlighted) {
                return PlayerWidget1(
                  number: receivedNumber,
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
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Reserve Bench',
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
            ),
            if (canEdit)
              TextButton.icon(
                onPressed: () => controller.addReserveSlot(),
                icon: Icon(Icons.add_circle_outline, color: AppColors.secondaryColor, size: 20.sp),
                label: Text(
                  'Add New',
                  style: TextStyle(
                    color: AppColors.secondaryColor,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                ),
              ),
          ],
        ),
        SizedBox(height: 12.h),
        SizedBox(
          height: 130.h,
          child: Obx(
            () => ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: controller.reservePlayers.length,
              separatorBuilder: (context, index) => SizedBox(width: 10.w),
              itemBuilder: (context, index) {
                final player = controller.reservePlayers[index];
                return ReservePositionTarget(
                  index: index,
                  player: player,
                  onDrop: canEdit ? _onReserveDrop : null,
                );
              },
            ),
          ),
        ),
        SizedBox(height: 32.h),
        if (canEdit)
          Obx(
                () => LineupActionButtons(
              isPublishing: controller.isPublishing.value,
              onSave: (){},
              onClear: controller.clearLineup,
              onPublish: controller.isPublishing.value
                  ? () {}
                  : () async {
                await controller.publishLineup();
                //await upcomingMatchController.fetchMatchDetails();
              },
              confirmColor: AppColors.completedMatchInfoIcon,
              clearColor: AppColors.primaryColor.withAlpha(50),
              publishColor: AppColors.tertiaryColor,
            ),
          ),
      ],
    );
  }
}
