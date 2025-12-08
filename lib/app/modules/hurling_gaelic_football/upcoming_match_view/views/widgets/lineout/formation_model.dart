// formation_model.dart - Formation configuration models (CORRECTED)

import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football/upcoming_match_view/views/widgets/lineout/formations.dart';
import 'player_lineup_models.dart'; // Import PositionConfig from here

/// Represents a single position in a formation
class FormationPosition {
  final int positionNumber;
  final String positionName;
  final String positionCode; // e.g., 'GK', 'CB', 'LW'
  final double top;
  final double left;
  final String? description; // e.g., 'Goalkeeper', 'Center Back'

  FormationPosition({
    required this.positionNumber,
    required this.positionName,
    required this.positionCode,
    required this.top,
    required this.left,
    this.description,
  });

  /// Convert FormationPosition to PositionConfig
  PositionConfig toPositionConfig() {
    return PositionConfig(
      positionNumber: positionNumber,
      positionName: positionName,
      top: top,
      left: left,
    );
  }

  @override
  String toString() =>
      'Position $positionNumber: $positionName ($positionCode)';
}

/// Base formation class
abstract class SoccerFormation {
  /// Formation name (e.g., '4-3-3', '4-2-3-1')
  String get formationName;

  /// Formation code (e.g., 'FORMATION_433')
  String get formationCode;

  /// Number of starting players
  int get playerCount;

  /// Get positions for this formation given field width
  List<FormationPosition> getFormationPositions(double fieldWidth);

  /// Get PositionConfig positions for SportFieldWidget
  List<PositionConfig> getPositions(double fieldWidth) {
    return getFormationPositions(
      fieldWidth,
    ).map((pos) => pos.toPositionConfig()).toList();
  }

  /// Position names map for this formation
  Map<int, String> get positionNames;
}

/// Factory class to get formations
class FormationFactory {
  static SoccerFormation getFormation(String formationCode) {
    switch (formationCode) {
      case 'FORMATION_433':
        return Formation433();
      case 'FORMATION_4231':
        return Formation4231();
      case 'FORMATION_352':
        return Formation352();
      case 'FORMATION_442':
        return Formation442();
      case 'FORMATION_GAA_33233':
        return Formation33233GAA();
      case 'FORMATION_GAA_42233':
        return Formation42233GAA();
      case 'FORMATION_GAA_34232':
        return Formation34232GAA();
      case 'FORMATION_RUGBY_STANDARD':
        return FormationRugby();
      case 'FORMATION_AFL': // ADDED: AFL case
        return FormationAFL();
      default:
        return Formation433(); // Default formation
    }
  }

  static List<String> availableFormations() {
    return [
      'FORMATION_433',
      'FORMATION_4231',
      'FORMATION_352',
      'FORMATION_442',
      'FORMATION_GAA_33233',
      'FORMATION_GAA_42233',
      'FORMATION_GAA_34232',
      'FORMATION_RUGBY_STANDARD',
      'FORMATION_AFL',
    ];
  }

  static List<String> formationDisplayNames() {
    return [
      '4-3-3',
      '4-2-3-1',
      '3-5-2',
      '4-4-2',
      '3-3-2-3-3',
      '4-2-2-3-3',
      '3-4-2-3-2',
      'rugby',
      'AFL',
    ];
  }
}
