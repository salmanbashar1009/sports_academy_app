import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:sticky_headers/sticky_headers.dart';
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
  final upcomingMatchController = Get.find<UpcomingMatchViewController>();

  final _storage = const FlutterSecureStorage();

  // final sportName = await _storage.read(key: 'sport');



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
                    canEdit ? 'Drag players to field positions' : 'Lineup set by coach/admin',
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
                  padding: EdgeInsets.only(bottom: 8),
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
              onPlayerAssigned: canEdit ? controller.lineupManager.assignPlayerToPosition : null,
              onReserveSwapped: canEdit ? controller.lineupManager.swapReserveWithField : null,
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
                  : () {},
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
