// ignore_for_file: use_super_parameters

import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/sports/upcoming_match_view/views/widgets/lineout/player_lineup_models.dart';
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
          backgroundImage: NetworkImage(player.imageUrl!),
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

// Field Position Drag Target

class FieldPositionTarget extends StatelessWidget {
  final int position;
  final LineupPlayer? assignedPlayer;
  final double top;
  final double left;
  final Function(int position, LineupPlayer player) onPlayerAssigned;
  final Function(int reserveIndex, int position) onReserveSwapped;
  final Widget Function(String number, String? imageUrl, bool isHighlighted)
  playerWidgetBuilder;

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
      child: DragTarget<LineupPlayer>(
        onAccept: (player) {
          onPlayerAssigned(position, player);
        },
        builder: (context, candidateData, rejectedData) {
          final isHovering = candidateData.isNotEmpty;

          // IMPORTANT: The fixed badge always shows the POSITION number (1,2,3,...,11)
          // It NEVER changes when a player is assigned
          final badgeNumber = position.toString();

          // For the player widget builder:
          // - If occupied → pass the PLAYER'S jersey number (e.g. 9, 10)
          // - If empty → pass empty string or fallback (so PlayerWidget1 can hide number or show placeholder)
          final playerNumber = assignedPlayer != null
              ? assignedPlayer!.number.toString()
              : ''; // or ' ' or null — depending on how PlayerWidget1 handles empty

          return Stack(
            alignment: Alignment.center,
            children: [
              // 1. Fixed position badge (blue circle with position number)
              Container(
                width: 36.w,   // adjust size to match your design
                height: 36.h,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isHovering ? Colors.blueAccent : Colors.blue,
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    badgeNumber,   // ← always the fixed position (1–11)
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16. sp,
                    ),
                  ),
                ),
              ),

              // 2. Player avatar / placeholder (larger, centered or offset as needed)
              playerWidgetBuilder(
                playerNumber,                    // ← player's jersey or empty
                assignedPlayer?.imageUrl,        // avatar
                isHovering,
              ),
            ],
          );
        },
      ),
    );
  }
}

// class FieldPositionTarget extends StatelessWidget {
//   final int position;
//   final LineupPlayer? assignedPlayer;
//   final double top;
//   final double left;
//   final Function(int position, LineupPlayer player) onPlayerAssigned;
//   final Function(int reserveIndex, int position) onReserveSwapped;
//   final Widget Function(String number, String? imageUrl, bool isHighlighted)
//   playerWidgetBuilder;
//
//   const FieldPositionTarget({
//     super.key,
//     required this.position,
//     required this.assignedPlayer,
//     required this.top,
//     required this.left,
//     required this.onPlayerAssigned,
//     required this.onReserveSwapped,
//     required this.playerWidgetBuilder,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Positioned(
//       top: top,
//       left: left,
//       child: DragTarget<LineupPlayer>(
//         onAccept: (player) {
//           onPlayerAssigned(position, player);
//         },
//         // In FieldPositionTarget class
//
//         builder: (context, candidateData, rejectedData) {
//           final isHovering = candidateData.isNotEmpty;
//
//           final displayNumber = assignedPlayer == null
//               ? position.toString()          // ← Show position number when empty
//               : assignedPlayer!.number.toString();  // Show player's jersey when filled
//
//           return playerWidgetBuilder(
//             displayNumber,
//             assignedPlayer?.imageUrl,
//             isHovering,
//           );
//         },
//       ),
//     );
//   }
// }
// class FieldPositionTarget extends StatelessWidget {
//   final int position;
//   final LineupPlayer? assignedPlayer;
//   final double top;
//   final double left;
//   final Function(int position, LineupPlayer player) onPlayerAssigned;
//   final Function(int reserveIndex, int position) onReserveSwapped;
//   final Widget Function(String number, String? imageUrl, bool isHighlighted) playerWidgetBuilder;
//
//   const FieldPositionTarget({
//     Key? key,
//     required this.position,
//     required this.assignedPlayer,
//     required this.top,
//     required this.left,
//     required this.onPlayerAssigned,
//     required this.onReserveSwapped,
//     required this.playerWidgetBuilder,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Positioned(
//       top: top,
//       left: left,
//       child: DragTarget<DragData>(
//         onAcceptWithDetails: (details) {
//           if (details.data.isPlayer && details.data.player != null) {
//             onPlayerAssigned(position, details.data.player!);
//           } else if (details.data.isReserve && details.data.reserveIndex != null) {
//             onReserveSwapped(details.data.reserveIndex!, position);
//           }
//         },
//         builder: (context, candidateData, rejectedData) {
//           final isHovering = candidateData.isNotEmpty;
//           return playerWidgetBuilder(
//             position.toString(),
//             assignedPlayer?.imageUrl,
//             isHovering,
//           );
//         },
//       ),
//     );
//   }
// }

// Reserve Bench Drag Target
class ReserveBenchTarget extends StatelessWidget {
  final int index;
  final LineupPlayer? player;
  final Function(int index, LineupPlayer player) onPlayerAssigned;
  final Function(int index) onPlayerRemoved;
  final Widget Function(LineupPlayer? player, bool isHighlighted, VoidCallback onTap) reserveCardBuilder;

  const ReserveBenchTarget({
    Key? key,
    required this.index,
    required this.player,
    required this.onPlayerAssigned,
    required this.onPlayerRemoved,
    required this.reserveCardBuilder,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: DragTarget<DragData>(
        onAcceptWithDetails: (details) {
          if (details.data.isPlayer && details.data.player != null) {
            onPlayerAssigned(index, details.data.player!);
          }
        },
        builder: (context, candidateData, rejectedData) {
          return Draggable<DragData>(
            data: DragData.fromReserve(player, index),
            feedback: player != null
                ? Material(
                    color: Colors.transparent,
                    child: Opacity(
                      opacity: 0.7,
                      child: PlayerAvatar(player: player!),
                    ),
                  )
                : SizedBox.shrink(),
            childWhenDragging: player != null
                ? Opacity(
                    opacity: 0.3,
                    child: reserveCardBuilder(
                      player,
                      candidateData.isNotEmpty,
                      () => onPlayerRemoved(index),
                    ),
                  )
                : reserveCardBuilder(
                    player,
                    candidateData.isNotEmpty,
                    () => onPlayerRemoved(index),
                  ),
            child: reserveCardBuilder(
              player,
              candidateData.isNotEmpty,
              () => onPlayerRemoved(index),
            ),
          );
        },
      ),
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
          }).toList(),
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