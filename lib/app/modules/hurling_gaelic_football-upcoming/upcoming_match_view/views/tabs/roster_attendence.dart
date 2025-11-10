import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/shared_widgets/player_stats_card.dart';
import 'package:flutter/material.dart';

class RosterAttendanceTab extends StatelessWidget {
  const RosterAttendanceTab({super.key});

  @override
  Widget build(BuildContext context) {
    final players = [
      PlayerInfo('John Smith', 'Goalkeeper', PlayerStatus.confirmed),
      PlayerInfo('Mike Johnson', 'Defender', PlayerStatus.confirmed),
      PlayerInfo('Chris Wilson', 'Midfielder', PlayerStatus.pending),
      PlayerInfo('Alex Davis', 'Midfielder', PlayerStatus.confirmed),
      PlayerInfo('Tom Anderson', 'Forward', PlayerStatus.notConfirmed),
      PlayerInfo('Sam Clark', 'Forward', PlayerStatus.confirmed),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.completedMatchEditButtonBorder),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Team Roster',
                    style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
                  ),
                  const Text(
                    'Track Player availability',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
                  ),
                ],
              ),
            ),

            // Players List using Column instead of ListView
            Column(
              children: players
                  .map((player) => PlayerStatusCard(
                        name: player.name,
                        role: player.role,
                        status: player.status,
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${player.name} - ${player.role}'),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                      ))
                  .toList(),
            ),

            const Divider(),
            // Footer Section
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  
                  Column(
                    children: const [
                      Text(
                        '4',
                        style:
                            TextStyle(fontSize: 35, fontWeight: FontWeight.bold, color: AppColors.rosterGreen),
                      ),
                      Text(
                        'Confirmed',
                        style:
                            TextStyle(fontSize: 17, fontWeight: FontWeight.w400),
                      ),
                    ],
                  ),

                  Column(
                    children: const [
                      Text(
                        '1',
                        style:
                            TextStyle(fontSize: 35, fontWeight: FontWeight.bold, color: AppColors.rosterOrange),
                      ),
                      Text(
                        'Pending',
                        style:
                            TextStyle(fontSize: 17, fontWeight: FontWeight.w400),
                      ),
                      SizedBox(height: 4),
                    ],
                  ),
              
                  Column(
                    children: const [
                      Text(
                        '1',
                        style:
                            TextStyle(fontSize: 35, fontWeight: FontWeight.bold, color: AppColors.rosterRed),
                      ),
                      Text(
                        'Denied',
                        style:
                            TextStyle(fontSize: 17, fontWeight: FontWeight.w400),
                      ),
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

class PlayerInfo {
  final String name;
  final String role;
  final PlayerStatus status;

  PlayerInfo(this.name, this.role, this.status);
}