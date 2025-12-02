class LineupPlayer {
  final String name;
  final int number;
  final String imageUrl;

  LineupPlayer({
    required this.name,
    required this.number,
    required this.imageUrl,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LineupPlayer &&
          runtimeType == other.runtimeType &&
          number == other.number &&
          name == other.name;

  @override
  int get hashCode => number.hashCode ^ name.hashCode;
}

class DragData {
  final LineupPlayer? player;
  final int? reserveIndex;
  final bool isPlayer;
  final bool isReserve;

  DragData({
    this.player,
    this.reserveIndex,
    required this.isPlayer,
    required this.isReserve,
  });

  factory DragData.fromPlayer(LineupPlayer player) {
    return DragData(
      player: player,
      isPlayer: true,
      isReserve: false,
    );
  }

  factory DragData.fromReserve(LineupPlayer? player, int index) {
    return DragData(
      player: player,
      reserveIndex: index,
      isPlayer: false,
      isReserve: true,
    );
  }
}

class PositionConfig {
  final int positionNumber;
  final String positionName;
  final double top;
  final double left;

  PositionConfig({
    required this.positionNumber,
    required this.positionName,
    required this.top,
    required this.left,
  });
}