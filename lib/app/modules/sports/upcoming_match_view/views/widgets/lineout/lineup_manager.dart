// lib/app/modules/sports/upcoming_match_view/views/widgets/lineout/lineup_manager.dart

import 'package:bikelog_strive_app/app/modules/sports/upcoming_match_view/views/widgets/lineout/player_lineup_models.dart';
import 'package:flutter/material.dart';

class LineupManager extends ChangeNotifier {
  final Map<int, LineupPlayer?> assignedPlayers;
  final List<LineupPlayer?> reservePlayers;
  final List<LineupPlayer?> originalReservePlayers;
  final List<LineupPlayer> availablePlayers;
  final Map<int, String> positionNames;

  // New: Snapshot for last known state (loaded/published)
  Map<int, LineupPlayer?> snapshotAssigned = {};
  List<LineupPlayer?> snapshotReserves = [];

  LineupManager({
    required this.assignedPlayers,
    required this.reservePlayers,
    required this.availablePlayers,
    required this.positionNames,
  }) : originalReservePlayers = List<LineupPlayer?>.from(reservePlayers) {
    // Initial snapshot on creation
    updateSnapshot();
  }

  // Get players that are not assigned anywhere
  List<LineupPlayer> get unassignedPlayers {
    final assigned = assignedPlayers.values.whereType<LineupPlayer>().toList();
    final reserves = reservePlayers.whereType<LineupPlayer>().toList();
    return availablePlayers.where((player) {
      return !assigned.contains(player) && !reserves.contains(player);
    }).toList();
  }

  void assignPlayerToPosition(int position, LineupPlayer player) {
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
    notifyListeners();
  }

  void assignPlayerToReserve(int reserveIndex, LineupPlayer player) {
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
    notifyListeners();
  }

  void swapReserveWithField(int reserveIndex, int fieldPosition) {
    final reservePlayer = reservePlayers[reserveIndex];
    final fieldPlayer = assignedPlayers[fieldPosition];

    reservePlayers[reserveIndex] = fieldPlayer;
    assignedPlayers[fieldPosition] = reservePlayer;
    notifyListeners();
  }

  // New: Swap between two reserves (optional, if drags between reserves are enabled)
  void swapReserveWithReserve(int fromIndex, int toIndex) {
    final fromPlayer = reservePlayers[fromIndex];
    final toPlayer = reservePlayers[toIndex];

    reservePlayers[fromIndex] = toPlayer;
    reservePlayers[toIndex] = fromPlayer;
    notifyListeners();
  }

  void updateSnapshot() {
    snapshotAssigned = Map.from(assignedPlayers);
    snapshotReserves = List.from(reservePlayers);
  }

  void clearLineup() {
    assignedPlayers.clear();
    assignedPlayers.addAll(snapshotAssigned);
    reservePlayers.clear();
    reservePlayers.addAll(snapshotReserves);
    notifyListeners();
  }

  void removePlayerFromReserve(int index) {
    reservePlayers[index] = null;
    notifyListeners();
  }

  String getLineupReport() {
    StringBuffer report = StringBuffer();
    report.writeln('=== LINEOUT PUBLISHED ===');
    report.writeln('\n--- FIELD POSITIONS ---');

    assignedPlayers.forEach((position, player) {
      final positionName = positionNames[position] ?? 'Position $position';
      if (player != null) {
        report.writeln('$positionName: ${player.name} (#${player.number})');
      } else {
        report.writeln('$positionName: EMPTY');
      }
    });

    report.writeln('\n--- RESERVE BENCH ---');
    for (int i = 0; i < reservePlayers.length; i++) {
      final player = reservePlayers[i];
      if (player != null) {
        report.writeln('Reserve ${i + 1}: ${player.name} (#${player.number})');
      } else {
        report.writeln('Reserve ${i + 1}: EMPTY');
      }
    }

    report.writeln('\n--- UNASSIGNED PLAYERS ---');
    if (unassignedPlayers.isEmpty) {
      report.writeln('All players have been assigned');
    } else {
      for (var player in unassignedPlayers) {
        report.writeln('${player.name} (#${player.number})');
      }
    }

    report.writeln('\n=== END OF LINEOUT ===\n');
    return report.toString();
  }
}