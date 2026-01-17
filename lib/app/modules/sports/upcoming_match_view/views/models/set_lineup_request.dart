import '../../controllers/lineout_controller.dart';
import '../widgets/lineout/player_lineup_models.dart';

class SetLineupRequest {
  final List<LineupEntry> lineUp;
  final List<String> reservePlayers;

  const SetLineupRequest({
    required this.lineUp,
    required this.reservePlayers,
  });

  Map<String, dynamic> toJson() {
    return {
      'lineUp': lineUp.map((e) => e.toJson()).toList(),
      'reservePlayers': reservePlayers,
    };
  }

  factory SetLineupRequest.fromController(LineoutController controller) {
    final lineupEntries = <LineupEntry>[];

    controller.assignedPlayers.forEach((position, player) {
      if (player != null) {
        lineupEntries.add(LineupEntry(
          userId: player.userId,
          position: position,
        ));
      }
    });

    final reserves = controller.reservePlayers
        .whereType<LineupPlayer>()
        .map((player) => player.userId)
        .toList();

    return SetLineupRequest(
      lineUp: lineupEntries,
      reservePlayers: reserves,
    );
  }
}

class LineupEntry {
  final String userId;
  final int position;

  const LineupEntry({
    required this.userId,
    required this.position,
  });

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'position': position,
  };
}