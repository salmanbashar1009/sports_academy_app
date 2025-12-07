// formations.dart - Concrete formation implementations

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'formation_model.dart';

/// 4-3-3 Formation: 1 GK, 4 DEF, 3 MID, 3 FWD
class Formation433 extends SoccerFormation {
  @override
  String get formationName => '4-3-3';

  @override
  String get formationCode => 'FORMATION_433';

  @override
  int get playerCount => 11;

  // @override
  // String get description => 'Classic attacking formation with 3 forwards';

  @override
  Map<int, String> get positionNames => {
    1: 'GK (Goalkeeper)',
    2: 'LB (Left Back)',
    3: 'CB (Center Back)',
    4: 'CB (Center Back)',
    5: 'RB (Right Back)',
    6: 'LM (Left Midfield)',
    7: 'DM (Defensive Midfield)',
    8: 'RM (Right Midfield)',
    9: 'LW (Left Wing)',
    10: 'ST (Striker)',
    11: 'RW (Right Wing)',
  };

  @override
  List<FormationPosition> getFormationPositions(double fieldWidth) {
    final centerX = fieldWidth / 2 - 25.w;
    return [
      // Goalkeeper (1) - Centered
      FormationPosition(
        positionNumber: 1,
        positionName: 'GK',
        positionCode: 'GK',
        top: 20.h,
        left: centerX,
        description: 'Goalkeeper',
      ),
      // Defense Line (4 players)
      FormationPosition(
        positionNumber: 2,
        positionName: 'LB',
        positionCode: 'DEF',
        top: 90.h,
        left: 30.w,
        description: 'Left Back',
      ),
      FormationPosition(
        positionNumber: 3,
        positionName: 'CB',
        positionCode: 'DEF',
        top: 100.h,
        left: 100.w,
        description: 'Center Back',
      ),
      FormationPosition(
        positionNumber: 4,
        positionName: 'CB',
        positionCode: 'DEF',
        top: 100.h,
        left: fieldWidth - 150.w,
        description: 'Center Back',
      ),
      FormationPosition(
        positionNumber: 5,
        positionName: 'RB',
        positionCode: 'DEF',
        top: 90.h,
        left: fieldWidth - 80.w,
        description: 'Right Back',
      ),
      // Midfield Line (3 players)
      FormationPosition(
        positionNumber: 6,
        positionName: 'LM',
        positionCode: 'MID',
        top: 200.h,
        left: 30.w,
        description: 'Left Midfield',
      ),
      FormationPosition(
        positionNumber: 7,
        positionName: 'DM',
        positionCode: 'MID',
        top: 225.h,
        left: centerX,
        description: 'Defensive Midfield',
      ),
      FormationPosition(
        positionNumber: 8,
        positionName: 'RM',
        positionCode: 'MID',
        top: 200.h,
        left: fieldWidth - 80.w,
        description: 'Right Midfield',
      ),
      // Forward/Striker Line (3 players)
      FormationPosition(
        positionNumber: 9,
        positionName: 'LW',
        positionCode: 'FWD',
        top: 320.h,
        left: 30.w,
        description: 'Left Wing',
      ),
      FormationPosition(
        positionNumber: 10,
        positionName: 'ST',
        positionCode: 'FWD',
        top: 350.h,
        left: centerX,
        description: 'Striker',
      ),
      FormationPosition(
        positionNumber: 11,
        positionName: 'RW',
        positionCode: 'FWD',
        top: 320.h,
        left: fieldWidth - 80.w,
        description: 'Right Wing',
      ),
    ];
  }
}

/// 4-2-3-1 Formation: 1 GK, 4 DEF, 2 DM, 3 MID, 1 ST (More defensive)
class Formation4231 extends SoccerFormation {
  @override
  String get formationName => '4-2-3-1';

  @override
  String get formationCode => 'FORMATION_4231';

  @override
  int get playerCount => 11;

  // @override
  // String get description => 'Defensive formation with 2 defensive midfielders';

  @override
  Map<int, String> get positionNames => {
    1: 'GK (Goalkeeper)',
    2: 'LB (Left Back)',
    3: 'CB (Center Back)',
    4: 'CB (Center Back)',
    5: 'RB (Right Back)',
    6: 'DM (Defensive Midfield)',
    7: 'DM (Defensive Midfield)',
    8: 'LM (Left Midfield)',
    9: 'CAM (Attacking Midfield)',
    10: 'RM (Right Midfield)',
    11: 'ST (Striker)',
  };

  @override
  List<FormationPosition> getFormationPositions(double fieldWidth) {
    final centerX = fieldWidth / 2 - 25.w;
    return [
      // Goalkeeper (1)
      FormationPosition(
        positionNumber: 1,
        positionName: 'GK',
        positionCode: 'GK',
        top: 20.h,
        left: centerX,
        description: 'Goalkeeper',
      ),
      // Defense Line (4 players)
      FormationPosition(
        positionNumber: 2,
        positionName: 'LB',
        positionCode: 'DEF',
        top: 90.h,
        left: 30.w,
        description: 'Left Back',
      ),
      FormationPosition(
        positionNumber: 3,
        positionName: 'CB',
        positionCode: 'DEF',
        top: 100.h,
        left: 100.w,
        description: 'Center Back',
      ),
      FormationPosition(
        positionNumber: 4,
        positionName: 'CB',
        positionCode: 'DEF',
        top: 100.h,
        left: fieldWidth - 150.w,
        description: 'Center Back',
      ),
      FormationPosition(
        positionNumber: 5,
        positionName: 'RB',
        positionCode: 'DEF',
        top: 90.h,
        left: fieldWidth - 80.w,
        description: 'Right Back',
      ),
      // Defensive Midfield Line (2 players)
      FormationPosition(
        positionNumber: 6,
        positionName: 'DM',
        positionCode: 'MID',
        top: 180.h,
        left: 80.w,
        description: 'Defensive Midfield (Left)',
      ),
      FormationPosition(
        positionNumber: 7,
        positionName: 'DM',
        positionCode: 'MID',
        top: 180.h,
        left: fieldWidth - 130.w,
        description: 'Defensive Midfield (Right)',
      ),
      // Attacking Midfield Line (3 players)
      FormationPosition(
        positionNumber: 8,
        positionName: 'LM',
        positionCode: 'MID',
        top: 260.h,
        left: 30.w,
        description: 'Left Midfield',
      ),
      FormationPosition(
        positionNumber: 9,
        positionName: 'CAM',
        positionCode: 'MID',
        top: 270.h,
        left: centerX,
        description: 'Attacking Midfield',
      ),
      FormationPosition(
        positionNumber: 10,
        positionName: 'RM',
        positionCode: 'MID',
        top: 260.h,
        left: fieldWidth - 80.w,
        description: 'Right Midfield',
      ),
      // Striker (1)
      FormationPosition(
        positionNumber: 11,
        positionName: 'ST',
        positionCode: 'FWD',
        top: 350.h,
        left: centerX,
        description: 'Striker',
      ),
    ];
  }
}

/// 3-5-2 Formation: 1 GK, 3 DEF, 5 MID, 2 ST (Wing-back heavy)
class Formation352 extends SoccerFormation {
  @override
  String get formationName => '3-5-2';

  @override
  String get formationCode => 'FORMATION_352';

  @override
  int get playerCount => 11;

  // @override
  // String get description =>
  //     'Attacking formation with 5 midfielders and wing-backs';

  @override
  Map<int, String> get positionNames => {
    1: 'GK (Goalkeeper)',
    2: 'CB (Center Back)',
    3: 'CB (Center Back)',
    4: 'CB (Center Back)',
    5: 'LWB (Left Wing-Back)',
    6: 'LM (Left Midfield)',
    7: 'CM (Central Midfield)',
    8: 'RM (Right Midfield)',
    9: 'RWB (Right Wing-Back)',
    10: 'ST (Striker)',
    11: 'ST (Striker)',
  };

  @override
  List<FormationPosition> getFormationPositions(double fieldWidth) {
    final centerX = fieldWidth / 2 - 25.w;
    return [
      // Goalkeeper (1)
      FormationPosition(
        positionNumber: 1,
        positionName: 'GK',
        positionCode: 'GK',
        top: 20.h,
        left: centerX,
        description: 'Goalkeeper',
      ),
      // Defense Line (3 players)
      FormationPosition(
        positionNumber: 2,
        positionName: 'CB',
        positionCode: 'DEF',
        top: 100.h,
        left: 50.w,
        description: 'Center Back (Left)',
      ),
      FormationPosition(
        positionNumber: 3,
        positionName: 'CB',
        positionCode: 'DEF',
        top: 100.h,
        left: centerX,
        description: 'Center Back (Center)',
      ),
      FormationPosition(
        positionNumber: 4,
        positionName: 'CB',
        positionCode: 'DEF',
        top: 100.h,
        left: fieldWidth - 100.w,
        description: 'Center Back (Right)',
      ),
      // Wing-backs & Midfield Line (5 players)
      FormationPosition(
        positionNumber: 5,
        positionName: 'LWB',
        positionCode: 'MID',
        top: 230.h,
        left: 20.w,
        description: 'Left Wing-Back',
      ),
      FormationPosition(
        positionNumber: 6,
        positionName: 'LM',
        positionCode: 'MID',
        top: 200.h,
        left: 90.w,
        description: 'Left Midfield',
      ),
      FormationPosition(
        positionNumber: 7,
        positionName: 'CM',
        positionCode: 'MID',
        top: 250.h,
        left: centerX,
        description: 'Central Midfield',
      ),
      FormationPosition(
        positionNumber: 8,
        positionName: 'RM',
        positionCode: 'MID',
        top: 200.h,
        left: fieldWidth - 140.w,
        description: 'Right Midfield',
      ),
      FormationPosition(
        positionNumber: 9,
        positionName: 'RWB',
        positionCode: 'MID',
        top: 230.h,
        left: fieldWidth - 70.w,
        description: 'Right Wing-Back',
      ),
      // Striker (1)
      FormationPosition(
        positionNumber: 10,
        positionName: 'ST',
        positionCode: 'FWD',
        top: 350.h,
        left: centerX - 40.w,
        description: 'Striker',
      ),
      FormationPosition(
        positionNumber: 11,
        positionName: 'ST',
        positionCode: 'FWD',
        top: 350.h,
        left: centerX + 40.w,
        description: 'Striker',
      ),
    ];
  }
}


/// 4-4-2 Formation: 1 GK, 4 DEF, 4 MID, 2 ST (Balanced)
class Formation442 extends SoccerFormation {
  @override
  String get formationName => '4-4-2';

  @override
  String get formationCode => 'FORMATION_442';

  @override
  int get playerCount => 11;

  // @override
  // String get description => 'Attacking formation with 5 midfielders and wing-backs';

  @override
  Map<int, String> get positionNames => {
    1: 'GK (Goalkeeper)',
    2: 'LB (Left Back)',
    3: 'CB (Center Back)',
    4: 'CB (Center Back)',
    5: 'RB (Right Back)',
    6: 'LWB (Left Wing-Back)',
    7: 'LM (Left Midfield)',
    8: 'RM (Right Midfield)',
    9: 'RWB (Right Wing-Back)',
    10: 'ST (Striker)',
    11: 'ST (Striker)',
  };

  @override
  List<FormationPosition> getFormationPositions(double fieldWidth) {
    final centerX = fieldWidth / 2 - 25.w;
    return [
      // Goalkeeper (1)
      FormationPosition(
        positionNumber: 1,
        positionName: 'GK',
        positionCode: 'GK',
        top: 20.h,
        left: centerX,
        description: 'Goalkeeper',
      ),
      // Defense Line (4 players)
      FormationPosition(
        positionNumber: 2,
        positionName: 'LB',
        positionCode: 'DEF',
        top: 120.h,
        left: 30.w,
        description: 'Left Back',
      ),
      FormationPosition(
        positionNumber: 3,
        positionName: 'CB',
        positionCode: 'DEF',
        top: 100.h,
        left: 100.w,
        description: 'Center Back (Center)',
      ),
      FormationPosition(
        positionNumber: 4,
        positionName: 'CB',
        positionCode: 'DEF',
        top: 100.h,
        left: 180.w,
        description: 'Center Back (Center)',
      ),
      FormationPosition(
        positionNumber: 5,
        positionName: 'RB',
        positionCode: 'DEF',
        top: 120.h,
        left: fieldWidth - 80.w,
        description: 'Right Back',
      ),
      // Wing-backs & Midfield Line (4 players)
      FormationPosition(
        positionNumber: 6,
        positionName: 'LWB',
        positionCode: 'MID',
        top: 250.h,
        left: 20.w,
        description: 'Left Wing-Back',
      ),
      FormationPosition(
        positionNumber: 7,
        positionName: 'LM',
        positionCode: 'MID',
        top: 230.h,
        left: 90.w,
        description: 'Left Midfield',
      ),
      FormationPosition(
        positionNumber: 8,
        positionName: 'RM',
        positionCode: 'MID',
        top: 230.h,
        left: fieldWidth - 140.w,
        description: 'Right Midfield',
      ),
      FormationPosition(
        positionNumber: 9,
        positionName: 'RWB',
        positionCode: 'MID',
        top: 250.h,
        left: fieldWidth - 70.w,
        description: 'Right Wing-Back',
      ),
      // Striker (2)
      FormationPosition(
        positionNumber: 10,
        positionName: 'ST',
        positionCode: 'LST',
        top: 350.h,
        left: centerX - 40.w,
        description: 'Striker',
      ),
      FormationPosition(
        positionNumber: 11,
        positionName: 'ST',
        positionCode: 'RST',
        top: 350.h,
        left: centerX + 40.w,
        description: 'Striker',
      ),
    ];
  }
}




/// 4-4-2 Formation: 1 GK, 6 DEF, 2 MID, 3 HF, 3 ST
class Formation33233GAA extends SoccerFormation {
  @override
  String get formationName => '3-3-2-3-3';

  @override
  String get formationCode => 'FORMATION_GAA_33233';

  @override
  int get playerCount => 15;

  @override
  Map<int, String> get positionNames => {
    1: 'Goalkeeper',
    2: 'Right Corner Back',
    3: 'Full Back',
    4: 'Left Corner Back',
    5: 'Right Half Back',
    6: 'Centre Back',
    7: 'Left Half Back',
    8: 'Midfield',
    9: 'Midfield',
    10: 'Right Half Forward',
    11: 'Centre Half Forward',
    12: 'Left Half Forward',
    13: 'Right Corner Forward',
    14: 'Full Forward',
    15: 'Left Corner Forward',
  };

  @override
  List<FormationPosition> getFormationPositions(double fieldWidth) {
    final centerX = fieldWidth / 2 - 25.w;

    return [
      FormationPosition(
        positionNumber: 1,
        positionName: 'Goalkeeper',
        positionCode: 'GK',
        top: 20.h,
        left: centerX,
        description: 'Goalkeeper',
      ),
      FormationPosition(
        positionNumber: 2,
        positionName: 'Right Corner Back',
        positionCode: 'FB',
        top: 80.h,
        left: centerX + 100.w,
        description: 'Right Corner Back',
      ),
      FormationPosition(
        positionNumber: 3,
        positionName: 'Full Back',
        positionCode: 'FB',
        top: 80.h,
        left: centerX,
        description: 'Full Back',
      ),
      FormationPosition(
        positionNumber: 4,
        positionName: 'Left Corner Back',
        positionCode: 'FB',
        top: 80.h,
        left: centerX - 100.w,
        description: 'Left Corner Back',
      ),

      FormationPosition(
        positionNumber: 5,
        positionName: 'Right Half Back',
        positionCode: 'HB',
        top: 150.h,
        left: centerX + 100.w,
        description: 'Right Half Back',
      ),
      FormationPosition(
        positionNumber: 6,
        positionName: 'Centre Back',
        positionCode: 'HB',
        top: 150.h,
        left: centerX,
        description: 'Centre Back',
      ),
      FormationPosition(
        positionNumber: 7,
        positionName: 'Left Half Back',
        positionCode: 'HB',
        top: 150.h,
        left: centerX - 100.w,
        description: 'Left Half Back',
      ),

      FormationPosition(
        positionNumber: 8,
        positionName: 'Midfield',
        positionCode: 'MID',
        top: 225.h,
        left: centerX - 60.w,
        description: 'Midfield',
      ),
      FormationPosition(
        positionNumber: 9,
        positionName: 'Midfield',
        positionCode: 'MID',
        top: 225.h,
        left: centerX + 60.w,
        description: 'Midfield',
      ),

      FormationPosition(
        positionNumber: 10,
        positionName: 'Right Half Forward',
        positionCode: 'HF',
        top: 300.h,
        left: centerX + 100.w,
        description: 'Right Half Forward',
      ),
      FormationPosition(
        positionNumber: 11,
        positionName: 'Centre Half Forward',
        positionCode: 'HF',
        top: 310.h,
        left: centerX,
        description: 'Centre Half Forward',
      ),
      FormationPosition(
        positionNumber: 12,
        positionName: 'Left Half Forward',
        positionCode: 'HF',
        top: 300.h,
        left: centerX - 100.w,
        description: 'Left Half Forward',
      ),

      FormationPosition(
        positionNumber: 13,
        positionName: 'Right Corner Forward',
        positionCode: 'FF',
        top: 360.h,
        left: centerX + 100.w,
        description: 'Right Corner Forward',
      ),
      FormationPosition(
        positionNumber: 14,
        positionName: 'Full Forward',
        positionCode: 'FF',
        top: 370.h,
        left: centerX,
        description: 'Full Forward',
      ),
      FormationPosition(
        positionNumber: 15,
        positionName: 'Left Corner Forward',
        positionCode: 'FF',
        top: 360.h,
        left: centerX - 100.w,
        description: 'Left Corner Forward',
      ),
    ];
  }
}

