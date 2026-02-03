// lib/app/modules/sports/upcoming_match_view/views/widgets/lineout/lineup_widgets.dart

import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/sports/upcoming_match_view/views/widgets/lineout/player_lineup_models.dart';
import 'package:bikelog_strive_app/app/shared_widgets/reserve_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AvailablePlayersList extends StatelessWidget {
  final List<LineupPlayer> players;
  final double height;

  const AvailablePlayersList({
    Key? key,
    required this.players,
    this.height = 100,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: players.length,
        itemBuilder: (context, index) {
          final player = players[index];
          return Padding(
            padding: EdgeInsets.only(right: 12),
            child: Draggable<DragData>(
              data: DragData.fromPlayer(player),
              feedback: Material(
                color: Colors.transparent,
                child: Opacity(
                  opacity: 0.7,
                  child: PlayerAvatar(player: player),
                ),
              ),
              childWhenDragging: Opacity(
                opacity: 0.3,
                child: PlayerAvatar(player: player),
              ),
              child: PlayerAvatar(player: player),
            ),
          );
        },
      ),
    );
  }
}

// Player Avatar Widget
class PlayerAvatar extends StatelessWidget {
  final LineupPlayer player;
  final double radius;

  const PlayerAvatar({
    Key? key,
    required this.player,
    this.radius = 30,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: radius,
          backgroundImage: NetworkImage(player.imageUrl ?? ''),
        ),
        SizedBox(height: 4),
        Text(
          player.name,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
        Text(
          '#${player.number}',
          style: TextStyle(fontSize: 10, color: Colors.grey),
        ),
      ],
    );
  }
}

// Updated Field Position Drag Target - Now also Draggable if occupied
class FieldPositionTarget extends StatelessWidget {
  final int position;
  final LineupPlayer? assignedPlayer;
  final double top;
  final double left;
  final Function(int position, LineupPlayer player) onPlayerAssigned;
  final Function(int reserveIndex, int position) onReserveSwapped;
  final Widget Function(String number, String? imageUrl, bool isHighlighted) playerWidgetBuilder;

  const FieldPositionTarget({
    super.key,
    required this.position,
    required this.assignedPlayer,
    required this.top,
    required this.left,
    required this.onPlayerAssigned,
    required this.onReserveSwapped,
    required this.playerWidgetBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      left: left,
      child: DragTarget<DragData>(
        onAccept: (data) {
          if (data.isPlayer && data.player != null) {
            onPlayerAssigned(position, data.player!);
          } else if (data.isReserve && data.reserveIndex != null && data.player != null) {
            onReserveSwapped(data.reserveIndex!, position);
          }
        },
        builder: (context, candidateData, rejectedData) {
          final isHovering = candidateData.isNotEmpty;
          final displayNumber = assignedPlayer == null ? position.toString() : assignedPlayer!.number.toString();

          final childWidget = playerWidgetBuilder(displayNumber, assignedPlayer?.imageUrl, isHovering);

          // If there's a player assigned, wrap in Draggable to allow moving to other slots
          if (assignedPlayer != null) {
            return Draggable<DragData>(
              data: DragData.fromPlayer(assignedPlayer!),
              feedback: Opacity(
                opacity: 0.7,
                child: childWidget,
              ),
              childWhenDragging: Opacity(
                opacity: 0.3,
                child: childWidget,
              ),
              child: childWidget,
            );
          } else {
            return childWidget;
          }
        },
      ),
    );
  }
}

// Reserve Position Drag Target
class ReservePositionTarget extends StatelessWidget {
  final int index;
  final LineupPlayer? player;
  final Function(int index, LineupPlayer player) onPlayerAssigned;
  final Function(int index, int fieldPosition) onSwapWithField;

  const ReservePositionTarget({
    super.key,
    required this.index,
    required this.player,
    required this.onPlayerAssigned,
    required this.onSwapWithField,
  });

  @override
  Widget build(BuildContext context) {
    return DragTarget<DragData>(
      onAccept: (data) {
        if (data.isPlayer && data.player != null) {
          onPlayerAssigned(index, data.player!);
        } else if (data.isReserve && data.reserveIndex != null) {
          // Optional: swap between reserves
          // onSwapWithReserve(data.reserveIndex!, index);
        }
      },
      builder: (context, candidateData, rejectedData) {
        final isHovering = candidateData.isNotEmpty;
        return Draggable<DragData>(
          data: DragData.fromReserve(player, index),
          feedback: Opacity(opacity: 0.7, child: ReserveCard(player: player, isHighlighted: true, onTap: () {})),
          childWhenDragging: Opacity(opacity: 0.3, child: ReserveCard(player: player, isHighlighted: false, onTap: () {})),
          child: ReserveCard(
            player: player,
            isHighlighted: isHovering,
            onTap: () {}, // ← required! (can be empty if you don't want tap action)
          ),
        );
      },
    );
  }
}

// Sport Field Widget
class SportFieldWidget extends StatelessWidget {
  final String backgroundImagePath;
  final List<PositionConfig> positions;
  final Map<int, LineupPlayer?> assignedPlayers;

  // Callbacks are now nullable → allows disabling drag/drop in view-only mode
  final Function(int position, LineupPlayer player)? onPlayerAssigned;
  final Function(int reserveIndex, int position)? onReserveSwapped;

  final Widget Function(String number, String? imageUrl, bool isHighlighted)
  playerWidgetBuilder;

  final double height;

  const SportFieldWidget({
    super.key,
    required this.backgroundImagePath,
    required this.positions,
    required this.assignedPlayers,
    this.onPlayerAssigned,
    this.onReserveSwapped,
    required this.playerWidgetBuilder,
    this.height = 500,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: Colors.green[700],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          // Pitch background
          Center(
            child: Image.asset(
              backgroundImagePath,
              fit: BoxFit.contain,
              height: height - 20,
            ),
          ),

          // Position targets (drag & drop slots)
          ...positions.map((config) {
            final position = config.positionNumber;
            final player = assignedPlayers[position];

            return FieldPositionTarget(
              position: position,
              assignedPlayer: player,
              top: config.top,
              left: config.left,
              // Pass callbacks (they can be null → disables interaction)
              onPlayerAssigned: onPlayerAssigned!,
              onReserveSwapped: onReserveSwapped!,
              playerWidgetBuilder: playerWidgetBuilder,
            );
          }),
        ],
      ),
    );
  }
}

// Action Buttons Widget
class LineupActionButtons extends StatelessWidget {
  // final VoidCallback onConfirm;
  final VoidCallback onClear;
  final VoidCallback onPublish;
  final Color confirmColor;
  final Color clearColor;
  final Color publishColor;
  final bool? isPublishing;


  const LineupActionButtons({
    Key? key,
    // required this.onConfirm,
    required this.onClear,
    required this.onPublish,
    required this.confirmColor,
    required this.clearColor,
    required this.publishColor,
    this.isPublishing,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // _buildButton(
        //   context,
        //   icon: Icons.save_outlined,
        //   label: 'Confirm Lineout',
        //   textColor: Colors.white,
        //   color: confirmColor,
        //   onTap: onConfirm,
        // ),
        // SizedBox(height: 10),
        _buildButton(
          context,
          icon: Icons.delete_outline_rounded,
          label: 'Clear Lineout',
          textColor: AppColors.textColor,
          color: clearColor,
          onTap: onClear,
        ),
        SizedBox(height: 10),
        _buildButton(
          context,
          icon: Icons.send,
          textColor: AppColors.textColor,
          label: isPublishing == true ? 'Processing...' : 'Publish Lineout',
          color: publishColor,
          onTap: onPublish,
        ),
      ],
    );
  }

  Widget _buildButton(
      BuildContext context, {
        required IconData icon,
        required String label,
        required Color color,
        required Color textColor,
        required VoidCallback onTap,
      }) {
    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: textColor),
              SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: textColor,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}