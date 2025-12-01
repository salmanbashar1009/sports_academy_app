// ignore_for_file: deprecated_member_use

import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/shared_widgets/available_players_widget.dart';
import 'package:bikelog_strive_app/app/shared_widgets/reserve_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

class LineoutTab extends StatefulWidget {
  const LineoutTab({super.key});

  @override
  State<LineoutTab> createState() => _LineoutTabState();
}

class _LineoutTabState extends State<LineoutTab> {
  // Map to store assigned players by position
  final Map<int, Player?> assignedPlayers = {
    1: null,
    2: null,
    3: null,
    4: null,
    5: null,
    6: null,
    7: null,
    8: null,
    9: null,
    10: null,
    11: null,
  };

  // Reserve players (max 3)
  final List<Player?> reservePlayers = [null, null, null];

  late List<Player> availablePlayers;

  @override
  void initState() {
    super.initState();
    availablePlayers = [
      Player(
        name: 'Alex',
        number: 9,
        imageUrl: 'https://i.pravatar.cc/150?img=1',
      ),
      Player(
        name: 'Brian',
        number: 10,
        imageUrl: 'https://i.pravatar.cc/150?img=2',
      ),
      Player(
        name: 'Carlos',
        number: 11,
        imageUrl: 'https://i.pravatar.cc/150?img=3',
      ),
      Player(
        name: 'Diana',
        number: 6,
        imageUrl: 'https://i.pravatar.cc/150?img=4',
      ),
      Player(
        name: 'Ethan',
        number: 7,
        imageUrl: 'https://i.pravatar.cc/150?img=5',
      ),
      Player(
        name: 'Fatima',
        number: 8,
        imageUrl: 'https://i.pravatar.cc/150?img=6',
      ),
      Player(
        name: 'Gabriel',
        number: 2,
        imageUrl: 'https://i.pravatar.cc/150?img=7',
      ),
      Player(
        name: 'Hannah',
        number: 3,
        imageUrl: 'https://i.pravatar.cc/150?img=8',
      ),
      Player(
        name: 'Ivan',
        number: 4,
        imageUrl: 'https://i.pravatar.cc/150?img=9',
      ),
      Player(
        name: 'Ivan2',
        number: 1,
        imageUrl: 'https://i.pravatar.cc/150?img=12',
      ),
      Player(
        name: 'Jasmine',
        number: 5,
        imageUrl: 'https://i.pravatar.cc/150?img=10',
      ),
    ];
  }

  // Get players that are not assigned anywhere
  List<Player> get unassignedPlayers {
    final assigned = assignedPlayers.values.whereType<Player>().toList();
    final reserves = reservePlayers.whereType<Player>().toList();
    return availablePlayers.where((player) {
      return !assigned.contains(player) && !reserves.contains(player);
    }).toList();
  }

  void assignPlayerToPosition(int position, Player player) {
    setState(() {
      // Remove player from other positions if already assigned
      assignedPlayers.forEach((key, value) {
        if (value == player && key != position) {
          assignedPlayers[key] = null;
        }
      });
      // Remove from reserves if there
      for (int i = 0; i < reservePlayers.length; i++) {
        if (reservePlayers[i] == player) {
          reservePlayers[i] = null;
        }
      }
      assignedPlayers[position] = player;
    });
  }

  void assignPlayerToReserve(int reserveIndex, Player player) {
    setState(() {
      // Remove player from positions if already assigned
      assignedPlayers.forEach((key, value) {
        if (value == player) {
          assignedPlayers[key] = null;
        }
      });
      // Remove from other reserves
      for (int i = 0; i < reservePlayers.length; i++) {
        if (reservePlayers[i] == player && i != reserveIndex) {
          reservePlayers[i] = null;
        }
      }
      reservePlayers[reserveIndex] = player;
    });
  }

  void clearLineout() {
    setState(() {
      assignedPlayers.updateAll((key, value) => null);
      reservePlayers.fillRange(0, reservePlayers.length, null);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Modified AvailablePlayersWidget with Draggable
          _buildAvailablePlayers(),

          SizedBox(height: 20),

          // Player Field formation area
          Container(
            width: double.infinity,
            height: 500.h,
            decoration: BoxDecoration(
              color: Colors.green[700],
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final fieldWidth = constraints.maxWidth;
                final centerX = fieldWidth / 2 - 25.w; // Center minus half of player width
                
                return Stack(
                  children: [
                    _buildFieldLines(),

                    // Goalkeeper (1) - Centered
                    _buildDragTarget(1, top: 20.h, left: centerX),

                    // Defense Line (4 players)
                    _buildDragTarget(2, top: 90.h, left: 30.w),
                    _buildDragTarget(3, top: 100.h, left: 100.w),
                    _buildDragTarget(4, top: 100.h, left: fieldWidth - 150.w),
                    _buildDragTarget(5, top: 90.h, left: fieldWidth - 80.w),

                    // Midfield Line (3 players)
                    _buildDragTarget(6, top: 200.h, left: 30.w),
                    _buildDragTarget(7, top: 225.h, left: centerX),
                    _buildDragTarget(8, top: 200.h, left: fieldWidth - 80.w),

                    // Forward/Striker Line (3 players)
                    _buildDragTarget(9, top: 320.h, left: 30.w),
                    _buildDragTarget(10, top: 350.h, left: centerX),
                    _buildDragTarget(11, top: 320.h, left: fieldWidth - 80.w),
                  ],
                );
              },
            ),
          ),

          SizedBox(height: 20),
          Center(
            child: Text(
              'Reserve Bench\'s',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(height: 10),
          Row(
            children: [
              _buildReserveDragTarget(0),
              SizedBox(width: 16.w),
              _buildReserveDragTarget(1),
              SizedBox(width: 16.w),
              _buildReserveDragTarget(2),
            ],
          ),
          SizedBox(height: 20.h),

          Material(
            elevation: 2,
            borderRadius: BorderRadius.circular(10.r),
            child: Utils.primaryButton(
              context: context,
              backgroundColor: AppColors.completedMatchInfoIcon,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.save_outlined, color: AppColors.primaryColor),
                  SizedBox(width: 8.w),
                  Text(
                    'Confirm Lineout',
                    style: TextStyle(
                      color: AppColors.primaryColor,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
              onTap: () {
                // Implement confirm logic
                debugPrint('Assigned players: $assignedPlayers');
                debugPrint('Reserve players: $reservePlayers');
              },
            ),
          ),

          SizedBox(height: 10),

          Utils.primaryButton(
            context: context,
            backgroundColor: AppColors.primaryColor,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.delete_outline_rounded, color: AppColors.textColor),
                SizedBox(width: 8.w),
                Text(
                  'Clear Lineout',
                  style: TextStyle(
                    color: AppColors.textColor,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
            onTap: clearLineout,
          ),

          SizedBox(height: 10),

          Utils.primaryButton(
            context: context,
            backgroundColor: AppColors.tertiaryColor,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  'assets/icons/send.svg',
                  color: AppColors.textColor,
                  height: 18.h,
                ),
                SizedBox(width: 8.w),
                Text(
                  'Publish Lineout',
                  style: TextStyle(
                    color: AppColors.textColor,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
            onTap: () {
              // Implement publish logic
            },
          ),

          SizedBox(height: 20.h),

          Center(
            child: Text(
              "Drag attending players to jersey slots. Only attending players shown.",
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.greyColor, fontSize: 16.sp),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvailablePlayers() {
    return Container(
      height: 100.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: unassignedPlayers.length,
        itemBuilder: (context, index) {
          final player = unassignedPlayers[index];
          return Padding(
            padding: EdgeInsets.only(right: 12.w),
            child: Draggable<Player>(
              data: player,
              feedback: Material(
                color: Colors.transparent,
                child: Opacity(opacity: 0.7, child: _buildPlayerAvatar(player)),
              ),
              childWhenDragging: Opacity(
                opacity: 0.3,
                child: _buildPlayerAvatar(player),
              ),
              child: _buildPlayerAvatar(player),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPlayerAvatar(Player player) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 30.r,
          backgroundImage: NetworkImage(player.imageUrl),
        ),
        SizedBox(height: 4.h),
        Text(
          player.name,
          style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w500),
        ),
        Text(
          '#${player.number}',
          style: TextStyle(fontSize: 10.sp, color: AppColors.greyColor),
        ),
      ],
    );
  }

  Widget _buildDragTarget(
    int position, {
    required double top,
    required double left,
  }) {
    final player = assignedPlayers[position];

    return Positioned(
      top: top,
      left: left,
      child: DragTarget<Player>(
        onAcceptWithDetails: (details) {
          assignPlayerToPosition(position, details.data);
        },
        builder: (context, candidateData, rejectedData) {
          final isHovering = candidateData.isNotEmpty;
          return PlayerWidget1(
            number: position.toString(),
            imageUrl: player?.imageUrl,
            isAsset: false,
            isHighlighted: isHovering,
          );
        },
      ),
    );
  }

  Widget _buildReserveDragTarget(int index) {
    final player = reservePlayers[index];

    return Expanded(
      child: DragTarget<Player>(
        onAcceptWithDetails: (details) {
          assignPlayerToReserve(index, details.data);
        },
        builder: (context, candidateData, rejectedData) {
          return ReserveCard(
            player: player,
            isHighlighted: candidateData.isNotEmpty,
            onTap: () {
              if (player != null) {
                setState(() {
                  reservePlayers[index] = null;
                });
              }
            },
          );
        },
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: 50.w,
      height: 50.h,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.grey[300],
      ),
      child: Icon(
        Icons.person_outline,
        color: Colors.grey[600],
        size: 30.sp,
      ),
    );
  }

  Widget _buildFieldLines() {
    return Center(
      child: Image.asset(
        'assets/game_pitch/hurling.png',
        fit: BoxFit.contain,
        height: 480.h,
      ),
    );
  }
}