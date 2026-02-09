import 'package:bikelog_strive_app/app/modules/sports/upcoming_match_view/views/widgets/lineout/player_lineup_models.dart';
import 'package:flutter/material.dart';

class LineupManager extends ChangeNotifier {
  final Map<int, LineupPlayer?> assignedPlayers;
  final List<LineupPlayer?> reservePlayers;
  final List<LineupPlayer> availablePlayers;
  final Map<int, String> positionNames;

  // Snapshot used only for publish/reload – not for clear
  Map<int, LineupPlayer?> snapshotAssigned = {};
  List<LineupPlayer?> snapshotReserves = [];

  LineupManager({
    required this.assignedPlayers,
    required this.reservePlayers,
    required this.availablePlayers,
    required this.positionNames,
  }) {
    updateSnapshot();
  }

  List<LineupPlayer> get unassignedPlayers {
    final assigned = assignedPlayers.values.whereType<LineupPlayer>().toList();
    final reserves = reservePlayers.whereType<LineupPlayer>().toList();
    return availablePlayers.where((player) {
      return !assigned.contains(player) && !reserves.contains(player);
    }).toList();
  }

  void assignPlayerToPosition(int position, LineupPlayer player) {
    // Remove from other positions/reserves if already there
    assignedPlayers.forEach((key, value) {
      if (value == player && key != position) assignedPlayers[key] = null;
    });
    for (int i = 0; i < reservePlayers.length; i++) {
      if (reservePlayers[i] == player) reservePlayers[i] = null;
    }
    assignedPlayers[position] = player;
    notifyListeners();
  }

  void assignPlayerToReserve(int reserveIndex, LineupPlayer player) {
    // Remove from positions and other reserves
    assignedPlayers.forEach((key, value) {
      if (value == player) assignedPlayers[key] = null;
    });
    for (int i = 0; i < reservePlayers.length; i++) {
      if (reservePlayers[i] == player && i != reserveIndex) reservePlayers[i] = null;
    }
    reservePlayers[reserveIndex] = player;
    notifyListeners();
  }

  void swapReserveWithField(int reserveIndex, int fieldPosition) {
    final reservePlayer = reservePlayers[reserveIndex];
    final fieldPlayer = assignedPlayers[fieldPosition];
    reservePlayers[reserveIndex] = fieldPlayer;
    assignedPlayers[fieldPosition] = reservePlayer;
    notifyListeners();
  }

  void removePlayerFromPosition(int position) {
    if (assignedPlayers.containsKey(position)) {
      assignedPlayers[position] = null;
      notifyListeners();
    }
  }

  void removePlayerFromReserve(int index) {
    if (index >= 0 && index < reservePlayers.length) {
      reservePlayers[index] = null;
      notifyListeners();
    }
  }

  void addReserveSlot() {
    reservePlayers.insert(0, null);
    notifyListeners();
  }

  // ── NEW HELPER: Remove player from wherever they are (field or reserve)
  void removePlayer(LineupPlayer player) {
    bool removed = false;

    // Try field
    assignedPlayers.forEach((key, value) {
      if (value?.userId == player.userId) {
        assignedPlayers[key] = null;
        removed = true;
      }
    });

    // Try reserves
    for (int i = 0; i < reservePlayers.length; i++) {
      if (reservePlayers[i]?.userId == player.userId) {
        reservePlayers[i] = null;
        removed = true;
      }
    }

    if (removed) {
      notifyListeners();
    }
  }

  void updateSnapshot() {
    snapshotAssigned = Map.from(assignedPlayers);
    snapshotReserves = List.from(reservePlayers);
  }

  void clearLineup() {
    final List<LineupPlayer> toRestore = [];

    assignedPlayers.forEach((_, p) {
      if (p != null) toRestore.add(p);
    });

    for (var p in reservePlayers) {
      if (p != null) toRestore.add(p);
    }

    for (final player in toRestore) {
      if (!availablePlayers.any((p) => p.userId == player.userId)) {
        availablePlayers.add(player);
      }
    }

    assignedPlayers.updateAll((_, __) => null);
    reservePlayers.fillRange(0, reservePlayers.length, null);

    notifyListeners();

    debugPrint("After clearLineup → available: ${availablePlayers.length}, unassigned: ${unassignedPlayers.length}");
  }

  String getLineupReport() {
    final buffer = StringBuffer('=== LINEOUT REPORT ===\n');

    buffer.writeln('\n--- FIELD POSITIONS ---');
    assignedPlayers.forEach((pos, p) {
      final name = positionNames[pos] ?? 'Pos $pos';
      buffer.writeln('$name: ${p?.name ?? 'EMPTY'} (#${p?.number ?? '-'})');
    });

    buffer.writeln('\n--- RESERVE BENCH ---');
    for (int i = 0; i < reservePlayers.length; i++) {
      final p = reservePlayers[i];
      buffer.writeln('Reserve ${i+1}: ${p?.name ?? 'EMPTY'} (#${p?.number ?? '-'})');
    }

    buffer.writeln('\n--- UNASSIGNED ---');
    final un = unassignedPlayers;
    if (un.isEmpty) {
      buffer.writeln('None');
    } else {
      for (var p in un) {
        buffer.writeln('${p.name} (#${p.number})');
      }
    }

    buffer.writeln('\n=== END ===\n');
    return buffer.toString();
  }
}
