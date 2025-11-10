import 'package:bikelog_strive_app/app/shared_widgets/available_players_widget.dart';
import 'package:flutter/material.dart';

class LineoutTab extends StatelessWidget {
  const LineoutTab({super.key});

  @override
  Widget build(BuildContext context) {

    final players = [
      Player(name: 'Alex', number: 9, imageUrl: 'https://i.pravatar.cc/150?img=1'),
      Player(name: 'Brian', number: 10, imageUrl: 'https://i.pravatar.cc/150?img=2'),
      Player(name: 'Carlos', number: 11, imageUrl: 'https://i.pravatar.cc/150?img=3'),
      Player(name: 'Diana', number: 6, imageUrl: 'https://i.pravatar.cc/150?img=4'),
      Player(name: 'Ethan', number: 7, imageUrl: 'https://i.pravatar.cc/150?img=5'),
      Player(name: 'Fatima', number: 8, imageUrl: 'https://i.pravatar.cc/150?img=6'),
      Player(name: 'Gabriel', number: 2, imageUrl: 'https://i.pravatar.cc/150?img=7'),
      Player(name: 'Hannah', number: 3, imageUrl: 'https://i.pravatar.cc/150?img=8'),
      Player(name: 'Ivan', number: 4, imageUrl: 'https://i.pravatar.cc/150?img=9'),
      Player(name: 'Ivan2', number: 1, imageUrl: 'https://i.pravatar.cc/150?img=12'),
      Player(name: 'Jasmine', number: 5, imageUrl: 'https://i.pravatar.cc/150?img=10'),
    ];

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AvailablePlayersWidget(
            players: players,
            onPlayerTap: (player) {
              debugPrint('Tapped: ${player.name}');
            },
          ),
        ],
      ),
    );
  }
}