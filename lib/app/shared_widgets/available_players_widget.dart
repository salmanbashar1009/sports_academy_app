import 'package:flutter/material.dart';

class Player {
  final String name;
  final int number;
  final String imageUrl;

  Player({required this.name, required this.number, required this.imageUrl});
}

class AvailablePlayersWidget extends StatelessWidget {
  final List<Player> players;
  final String title;
  final void Function(Player)? onPlayerTap;

  const AvailablePlayersWidget({
    super.key,
    required this.players,
    this.title = 'Available Players',
    this.onPlayerTap,
  });

  @override
  Widget build(BuildContext context) {
    // Top row: first 5 players
    final topRow = players.take(5).toList();
    // Bottom row: remaining 6 players
    final bottomRow = players.skip(5).take(6).toList();

    // Calculate dynamic radius once for all players
    final screenWidth = MediaQuery.of(context).size.width;
    final availableWidth = screenWidth - 32; // Subtract padding
    final dynamicRadius = (availableWidth / 6 - 16) / 2; // Based on max players (6)
    final finalRadius = dynamicRadius.clamp(18.0, 35.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 5),
        Text(
          'Drag to field positions',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey,
              ),
        ),
        const SizedBox(height: 20),
        _buildPlayerRow(topRow, context, finalRadius, 5),
        const SizedBox(height: 15),
        _buildPlayerRow(bottomRow, context, finalRadius, 6),
      ],
    );
  }

  Widget _buildPlayerRow(List<Player> players, BuildContext context, double radius, int rowType) {
    // Reduce spacing for top row (5 players), normal spacing for bottom row (6 players)
    final horizontalSpacing = rowType == 5 ? 6.0 : 5.0;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: players.map((player) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalSpacing),
            child: GestureDetector(
              onTap: () => onPlayerTap?.call(player),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: radius,
                    backgroundImage: NetworkImage(player.imageUrl),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: radius * 2.2,
                    child: Text(
                      player.name,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    player.number.toString(),
                    style: const TextStyle(
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}