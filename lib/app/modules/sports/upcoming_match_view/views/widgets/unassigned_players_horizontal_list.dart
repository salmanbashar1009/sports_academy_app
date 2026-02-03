// lib/app/modules/sports/upcoming_match_view/views/widgets/unassigned_players_horizontal_list.dart

import 'package:bikelog_strive_app/app/modules/sports/upcoming_match_view/views/widgets/lineout/player_lineup_models.dart' hide DragData;
import 'package:bikelog_strive_app/app/modules/sports/upcoming_match_view/views/widgets/lineout/lineup_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../shared_widgets/available_players_widget.dart';

class UnassignedPlayersHorizontalList extends StatelessWidget {
  final List<LineupPlayer> unassignedPlayers;
  final double height;

  const UnassignedPlayersHorizontalList({
    super.key,
    required this.unassignedPlayers,
    this.height = 80,
  });

  @override
  Widget build(BuildContext context) {
    if (unassignedPlayers.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: height.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
        itemCount: unassignedPlayers.length,
        itemBuilder: (context, index) {
          final player = unassignedPlayers[index];

          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Draggable<DragData>(
                  data: DragData.fromUnassigned(player),
                  feedback: Transform.scale(
                    scale: 1.3,
                    child: Opacity(
                      opacity: 0.9,
                      child: PlayerWidget1(
                        number: player.number.toString(),
                        imageUrl: player.imageUrl,
                        isAsset: false,
                        isHighlighted: true,
                        isSlot: false,
                      ),
                    ),
                  ),
                  childWhenDragging: Opacity(
                    opacity: 0.4,
                    child: PlayerWidget1(
                      number: player.number.toString(),
                      imageUrl: player.imageUrl,
                      isAsset: false,
                    ),
                  ),
                  child: PlayerWidget1(
                    number: player.number.toString(),
                    imageUrl: player.imageUrl,
                    isAsset: false,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  player.name,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}