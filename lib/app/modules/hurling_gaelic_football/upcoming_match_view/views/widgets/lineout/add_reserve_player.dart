import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football/upcoming_match_view/views/widgets/lineout/lineup_manager.dart';
import 'package:flutter/material.dart';

class AddReservePlayerDialog extends StatelessWidget {
  final LineupManager lineupManager;

  const AddReservePlayerDialog({super.key, required this.lineupManager});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      title: Text(
        'Add Reserve Player',
        style: TextStyle(color: AppColors.textColor),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: lineupManager.unassignedPlayers.isEmpty
            ? const Text(
                'No available players',
                style: TextStyle(color: AppColors.textColor),
              )
            : ListView.builder(
                shrinkWrap: true,
                itemCount: lineupManager.unassignedPlayers.length,
                itemBuilder: (context, index) {
                  final player = lineupManager.unassignedPlayers[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundImage: NetworkImage(player.imageUrl),
                      radius: 20,
                    ),
                    title: Text(
                      player.name,
                      style: TextStyle(color: AppColors.textColor),
                    ),
                    subtitle: Text(
                      'Number: ${player.number}',
                      style: TextStyle(color: AppColors.textColor),
                    ),
                    onTap: () {
                      final availableReserveIndex = lineupManager.reservePlayers
                          .indexWhere((p) => p == null);
                      if (availableReserveIndex != -1) {
                        lineupManager.assignPlayerToReserve(
                          availableReserveIndex,
                          player,
                        );
                        Navigator.of(context).pop();
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'All reserve positions are filled',
                              style: TextStyle(color: AppColors.textColor),
                            ),
                          ),
                        );
                      }
                    },
                  );
                },
              ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            
          },
          child: const Text(
            'Close',
            style: TextStyle(color: AppColors.textColor),
          ),
        ),
      ],
    );
  }
}
