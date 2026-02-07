// lib/app/modules/sports/upcoming_match_view/views/widgets/lineout/lineup_widgets.dart

import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/sports/upcoming_match_view/views/widgets/lineout/player_lineup_models.dart';
import 'package:bikelog_strive_app/app/shared_widgets/reserve_card.dart';
import 'package:flutter/material.dart';

// ── Unified drag payload ────────────────────────────────────────────────────
// Every Draggable in the lineup system carries a DragData.
// Every DragTarget accepts a DragData.
// This eliminates the type-mismatch that silently dropped drags before.

enum DragSourceType { unassigned, field, reserve }

class DragData {
  final LineupPlayer player;
  final DragSourceType sourceType;
  final int? fieldPosition;  // non-null when sourceType == field
  final int? reserveIndex;   // non-null when sourceType == reserve

  const DragData({
    required this.player,
    required this.sourceType,
    this.fieldPosition,
    this.reserveIndex,
  });

  factory DragData.fromUnassigned(LineupPlayer player) =>
      DragData(player: player, sourceType: DragSourceType.unassigned);

  factory DragData.fromField(LineupPlayer player, int position) =>
      DragData(player: player, sourceType: DragSourceType.field, fieldPosition: position);

  factory DragData.fromReserve(LineupPlayer player, int index) =>
      DragData(player: player, sourceType: DragSourceType.reserve, reserveIndex: index);
}

// ── AvailablePlayersList (unused legacy – kept for safety) ──────────────────
class AvailablePlayersList extends StatelessWidget {
  final List<LineupPlayer> players;
  final double height;

  const AvailablePlayersList({
    super.key,
    required this.players,
    this.height = 100,
  });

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
              data: DragData.fromUnassigned(player),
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

// ── PlayerAvatar ─────────────────────────────────────────────────────────────
class PlayerAvatar extends StatelessWidget {
  final LineupPlayer player;
  final double radius;

  const PlayerAvatar({
    super.key,
    required this.player,
    this.radius = 30,
  });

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

// ── FieldPositionTarget ──────────────────────────────────────────────────────
// Accepts DragData from ANY source (unassigned / reserve / another field slot).
// When occupied it is also Draggable<DragData> so it can be dropped onto
// reserve or another field slot.
class FieldPositionTarget extends StatelessWidget {
  final int position;
  final LineupPlayer? assignedPlayer;
  final double top;
  final double left;

  /// Called for every successful drop onto this slot.
  /// Signature: (targetPosition, dragData)
  final Function(int position, DragData data)? onDrop;

  final Widget Function(String number, String? imageUrl, bool isHighlighted) playerWidgetBuilder;

  const FieldPositionTarget({
    super.key,
    required this.position,
    required this.assignedPlayer,
    required this.top,
    required this.left,
    this.onDrop,
    required this.playerWidgetBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      left: left,
      child: DragTarget<DragData>(
        onWillAccept: (data) => data != null && onDrop != null,
        onAccept: (data) {
          onDrop?.call(position, data);
        },
        builder: (context, candidateData, rejectedData) {
          final isHovering = candidateData.isNotEmpty && onDrop != null;
          final displayNumber = assignedPlayer?.number.toString() ?? position.toString();
          final childWidget = playerWidgetBuilder(displayNumber, assignedPlayer?.imageUrl, isHovering);

          // Occupied + editable → also Draggable so user can drag it away
          if (assignedPlayer != null && onDrop != null) {
            return Draggable<DragData>(
              data: DragData.fromField(assignedPlayer!, position),
              feedback: Opacity(opacity: 0.7, child: childWidget),
              childWhenDragging: Opacity(opacity: 0.3, child: childWidget),
              child: childWidget,
            );
          }
          return childWidget;
        },
      ),
    );
  }
}

// ── ReservePositionTarget ────────────────────────────────────────────────────
// Accepts DragData from ANY source (unassigned / field / another reserve slot).
// When occupied it is also Draggable<DragData>.
class ReservePositionTarget extends StatelessWidget {
  final int index;
  final LineupPlayer? player;

  /// Called for every successful drop onto this reserve slot.
  /// Signature: (reserveIndex, dragData)
  final Function(int index, DragData data)? onDrop;

  const ReservePositionTarget({
    super.key,
    required this.index,
    required this.player,
    this.onDrop,
  });

  @override
  Widget build(BuildContext context) {
    final bool canInteract = onDrop != null;

    return DragTarget<DragData>(
      onWillAccept: (data) => data != null && canInteract,
      onAccept: (data) {
        onDrop?.call(index, data);
      },
      builder: (context, candidateData, rejectedData) {
        final isHovering = candidateData.isNotEmpty && canInteract;
        final card = ReserveCard(
          player: player,
          isHighlighted: isHovering,
          onTap: () {},
        );

        // Occupied + editable → also Draggable
        if (canInteract && player != null) {
          return Draggable<DragData>(
            data: DragData.fromReserve(player!, index),
            feedback: Opacity(
              opacity: 0.7,
              child: ReserveCard(player: player, isHighlighted: true, onTap: () {}),
            ),
            childWhenDragging: Opacity(
              opacity: 0.3,
              child: ReserveCard(player: player, isHighlighted: false, onTap: () {}),
            ),
            child: card,
          );
        }
        return card;
      },
    );
  }
}

// ── SportFieldWidget ─────────────────────────────────────────────────────────
class SportFieldWidget extends StatelessWidget {
  final String backgroundImagePath;
  final List<PositionConfig> positions;
  final Map<int, LineupPlayer?> assignedPlayers;

  /// Unified drop handler: (targetFieldPosition, dragData)
  final Function(int position, DragData data)? onFieldDrop;

  final Widget Function(String number, String? imageUrl, bool isHighlighted)
  playerWidgetBuilder;

  final double height;

  const SportFieldWidget({
    super.key,
    required this.backgroundImagePath,
    required this.positions,
    required this.assignedPlayers,
    this.onFieldDrop,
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
          Center(
            child: Image.asset(
              backgroundImagePath,
              fit: BoxFit.contain,
              height: height - 20,
            ),
          ),
          ...positions.map((config) {
            final position = config.positionNumber;
            final player = assignedPlayers[position];

            return FieldPositionTarget(
              position: position,
              assignedPlayer: player,
              top: config.top,
              left: config.left,
              onDrop: onFieldDrop,
              playerWidgetBuilder: playerWidgetBuilder,
            );
          }),
        ],
      ),
    );
  }
}

// ── LineupActionButtons ──────────────────────────────────────────────────────
class LineupActionButtons extends StatelessWidget {
  final VoidCallback onClear;
  final VoidCallback onPublish;
  final VoidCallback onSave;
  final Color confirmColor;
  final Color clearColor;
  final Color publishColor;
  final bool? isPublishing;

  const LineupActionButtons({
    super.key,
    required this.onClear,
    required this.onPublish,
    required this.onSave,
    required this.confirmColor,
    required this.clearColor,
    required this.publishColor,
    this.isPublishing,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildButton(
          context,
          icon: Icons.delete_outline_rounded,
          label: 'Save Lineout',
          textColor: AppColors.primaryColor,
          color: AppColors.secondaryColor,
          onTap: onSave,
        ),
        SizedBox(height: 10),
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