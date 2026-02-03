// lib/app/modules/sports/upcoming_match_view/views/tabs/lineout_tab.dart
// ignore_for_file: unused_field

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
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

  final _storage = const FlutterSecureStorage();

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

  // ── Unified field-drop handler ───────────────────────────────────────────
  // Called when anything is dropped onto a field slot.
  // Reads DragData.sourceType to decide which LineupManager method to call.
  void _onFieldDrop(int targetPosition, DragData data) {
    switch (data.sourceType) {
      case DragSourceType.unassigned:
        // Unassigned list → field slot
        controller.lineupManager.assignPlayerToPosition(
          targetPosition,
          data.player,
        );
        break;

      case DragSourceType.field:
        // Field slot → another field slot  (swap the two players)
        final sourcePos = data.fieldPosition!;
        if (sourcePos == targetPosition) return; // dropped on itself – ignore
        final currentAtTarget =
            controller.lineupManager.assignedPlayers[targetPosition];
        // Put dragged player into target
        controller.lineupManager.assignedPlayers[targetPosition] = data.player;
        // Put whatever was at target into the source slot
        controller.lineupManager.assignedPlayers[sourcePos] = currentAtTarget;
        controller.update();
        break;

      case DragSourceType.reserve:
        // Reserve bench → field slot  (swap reserve ↔ field)
        final reserveIdx = data.reserveIndex!;
        controller.lineupManager.swapReserveWithField(
          reserveIdx,
          targetPosition,
        );
        break;
    }
  }

  // ── Unified reserve-drop handler ─────────────────────────────────────────
  // Called when anything is dropped onto a reserve slot.
  void _onReserveDrop(int targetReserveIndex, DragData data) {
    switch (data.sourceType) {
      case DragSourceType.unassigned:
        // Unassigned list → reserve slot
        controller.lineupManager.assignPlayerToReserve(
          targetReserveIndex,
          data.player,
        );
        break;

      case DragSourceType.field:
        // Field slot → reserve bench  (swap field ↔ reserve)
        final fieldPos = data.fieldPosition!;
        controller.lineupManager.swapReserveWithField(
          targetReserveIndex,
          fieldPos,
        );
        break;

      case DragSourceType.reserve:
        // Reserve slot → another reserve slot (swap the two reserves)
        final sourceIdx = data.reserveIndex!;
        if (sourceIdx == targetReserveIndex) return;
        final tmp = controller.lineupManager.reservePlayers[targetReserveIndex];
        controller.lineupManager.reservePlayers[targetReserveIndex] =
            data.player;
        controller.lineupManager.reservePlayers[sourceIdx] = tmp;
        controller.update();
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

      final unassigned = controller.lineupManager.unassignedPlayers;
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
                    '${controller.savedFormationCode.isNotEmpty ? ' (Saved)' : ''}',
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
              // Unified drop handler – null when not editable so slots are not draggable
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

            return ReservePositionTarget(
              index: index,
              player: player,
              // Unified drop handler – null when not editable
              onDrop: canEdit ? _onReserveDrop : null,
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
                  : () async {
                      // Publish sends to server, then loadSavedLineup refreshes
                      // the local state from the authoritative backend response.
                      await controller.publishLineup();
                      await upcomingMatchController.fetchMatchDetails();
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
