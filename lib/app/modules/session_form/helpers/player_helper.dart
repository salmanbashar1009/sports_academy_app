import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:bikelog_strive_app/app/modules/sports/upcoming_match_view/controllers/lineout_controller.dart';

/// Helper for managing player data and tagged players
class PlayerHelper {
  /// Get tagged player IDs from LineoutController if available
  static List<String> getTaggedPlayerIds() {
    final List<String> taggedPlayerIds = [];

    try {
      if (Get.isRegistered<LineoutController>()) {
        final lineoutController = Get.find<LineoutController>();

        // Get available players
        taggedPlayerIds.addAll(
          lineoutController.availablePlayers
              .map((player) => player.userId)
              .where((id) => id.isNotEmpty && id != 'unknown'),
        );

        // Get unassigned players from controller
        taggedPlayerIds.addAll(
          lineoutController.unassignedPlayers.values
              .map((player) => player.userId)
              .where((id) => id.isNotEmpty && id != 'unknown'),
        );

        // Get unassigned players from lineupManager
        taggedPlayerIds.addAll(
          lineoutController.lineupManager.unassignedPlayers
              .map((player) => player.userId)
              .where((id) => id.isNotEmpty && id != 'unknown'),
        );

        // Remove duplicates while preserving order
        return taggedPlayerIds.toSet().toList();
      }
    } catch (e) {
      debugPrint('⚠️  Error getting tagged players: $e');
    }

    return [];
  }

  /// Extract player IDs from player names and mock data
  static List<String> getPlayerIdsFromNames(
    List<String> playerNames,
    List<Map<String, dynamic>> allPlayers,
  ) {
    return playerNames
        .map((name) {
          final player = allPlayers.firstWhere(
            (p) => p['name'] == name,
            orElse: () => {'id': ''},
          );
          return player['id']?.toString() ?? '';
        })
        .where((id) => id.isNotEmpty)
        .toList();
  }

  /// Resolve final player IDs list (priority: local selection > tagged players)
  static List<String> resolveFinalPlayerIds({
    required List<String> selectedPlayerIds,
    required List<String> taggedPlayerIds,
  }) {
    if (selectedPlayerIds.isNotEmpty) {
      return selectedPlayerIds;
    }
    if (taggedPlayerIds.isNotEmpty) {
      debugPrint('✅ Using LineoutController tagged players for session');
      return taggedPlayerIds;
    }
    return [];
  }
}
