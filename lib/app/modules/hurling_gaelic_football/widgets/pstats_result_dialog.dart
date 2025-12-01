// ignore_for_file: deprecated_member_use, dead_code

import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football/completed_match/views/tab/completed_match_utils/stat_item_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/utils.dart';
import 'stats_container.dart';

class PstatsResultDialog extends StatefulWidget {
  const PstatsResultDialog({super.key});

  @override
  State<PstatsResultDialog> createState() => _PstatsResultDialogState();
}

class _PstatsResultDialogState extends State<PstatsResultDialog> {
  static const String _selectPlayerLabel = 'Select Player';
  static const String _choosePlayerHint = 'Choose a player';
  static const String _selectedPlayerLabel = 'Selected Player';
  static const String _matchNotesLabel = 'Match Notes';
  static const String _matchNotesDescription =
  '''Coaches can record key observations, 
performance highlights, and 
improvement areas.''';

  String? selectedPlayer;
  bool sStatsExpanded = false;
  bool pStatsExpanded = false;

  final List<Map<String, String>> players = [
    {
      'id': '1',
      'name': 'Morphy Homer',
      'position': 'Counter Back',
      'avatar': 'assets/images/profile/Playerreq.jpg',
    },
    {
      'id': '2',
      'name': 'John Doe',
      'position': 'Forward',
      'avatar': 'assets/images/profile/Playerreq.jpg',
    },
  ];

  final List<StatItem1> playerStats = [
    StatItem1(label: "Goals", value: "2", isStarred: true),
    StatItem1(label: "Points Scored", value: "2", isStarred: true),
    StatItem1(label: "Assists", value: "1", isStarred: true),
    StatItem1(label: "Lost Possession", value: "0"),
    StatItem1(label: "Tackles", value: "2"),
    StatItem1(label: "Wides", value: "8.8 km"),
    StatItem1(label: "Turnovers Won", value: "1"),
    StatItem1(label: "Puckouts Won", value: "2"),
    StatItem1(label: "Possessions", value: "7.5 km"),
    StatItem1(label: "Frees Conceded", value: "0"),
    StatItem1(label: "Work Rate", value: "5"),
    StatItem1(label: "Minutes Played", value: "6"),
    StatItem1(label: "Frees Taken", value: "2"),
    StatItem1(label: "Frees Won", value: "1"),
    StatItem1(label: "Yellow Cards", value: "Yes"),
    StatItem1(label: "Red Cards", value: "No"),
  ];

  /// Retrieves player data by name
  Map<String, String>? _getPlayerByName(String name) {
    try {
      return players.firstWhere((p) => p['name'] == name);
    } catch (e) {
      return null;
    }
  }

  /// Builds the player avatar widget
  Widget _buildPlayerAvatar(String playerName) {
    final player = _getPlayerByName(playerName);
    if (player == null) return const SizedBox.shrink();

    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.primaryColor ?? Colors.blue,
          width: 2.w,
        ),
      ),
      child: CircleAvatar(
        radius: 32.r,
        backgroundImage: AssetImage(player['avatar']!),
      ),
    );
  }

  /// Builds the player details column
  Widget _buildPlayerDetails(String playerName) {
    final player = _getPlayerByName(playerName);
    if (player == null) return const SizedBox.shrink();

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            player['name']!,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textColor,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            player['position']!,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w400,
              color: AppColors.textColor.withOpacity(0.7) ?? Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the selected player info card
  Widget _buildSelectedPlayerCard() {
    if (selectedPlayer == null) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          _buildPlayerAvatar(selectedPlayer!),
          SizedBox(width: 16.w),
          _buildPlayerDetails(selectedPlayer!),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Player Selection Dropdown
              Utils.customDropdownContainer(
                context: context,
                title: _selectPlayerLabel,
                selectedColor: AppColors.textColor,
                value: selectedPlayer,
                items: players.map((p) => p['name']!).toList(),
                onChanged: (value) {
                  setState(() => selectedPlayer = value);
                },
                popupWidth: MediaQuery.of(context).size.width * 0.6,
                hintText: _choosePlayerHint,
                backgroundColor: Colors.white,
              ),
              SizedBox(height: 24.h),

              // Selected Player Section Title
              Text(
                _selectedPlayerLabel,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1a1a1a),
                ),
              ),
              SizedBox(height: 12.h),

              // Selected Player Info Card
              _buildSelectedPlayerCard(),

              // Stats Container
              StatsContainer(stats: playerStats),

              // Match Notes Section
              Text(
                _matchNotesLabel,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textColor,
                ),
              ),
              SizedBox(height: 5.h),
              Text(
                _matchNotesDescription,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textColor.withAlpha(190),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}