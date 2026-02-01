import 'package:flutter/material.dart';

class MatchCardWidget extends StatelessWidget {
  final String homeTeam;
  final String awayTeam;
  final String homeTeamLogo;
  final String awayTeamLogo;
  final int homeScore;
  final int awayScore;
  final String date;
  final String kickOffTime;
  final String stadium;
  final String matchResult; // 'Win', 'Loss', 'Draw', or empty
  final Color backgroundColor;

  const MatchCardWidget({
    super.key,
    this.homeTeam = 'Blue Hawks',
    this.awayTeam = 'Red City',
    this.homeTeamLogo = '',
    this.awayTeamLogo = '',
    this.homeScore = 2,
    this.awayScore = 1,
    this.date = 'Sun, Jun 22, 2025',
    this.kickOffTime = '18:30',
    this.stadium = 'Riverside Arena',
    this.matchResult = 'Win',
    this.backgroundColor = const Color(0xFFFFF9F5),
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE5E5E5), width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Row: Home Flag - Home Team - Score - Away Team - Away Flag
              Row(
                children: [
                  _teamLogo(homeTeamLogo),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      homeTeam,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF000000),
                      ),
                    ),
                  ),
                  Text(
                    '$homeScore - $awayScore',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF000000),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      awayTeam,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF000000),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _teamLogo(awayTeamLogo),
                ],
              ),
              const SizedBox(height: 24),

              // Date, Kick-off, and Stadium Info
              _buildInfoRow(
                icon: Icons.calendar_today_outlined,
                label: 'Date',
                value: date,
              ),
              const SizedBox(height: 16),
              _buildInfoRow(
                icon: Icons.access_time_outlined,
                label: 'Kick-off',
                value: kickOffTime,
              ),
              const SizedBox(height: 16),
              _buildInfoRow(
                icon: Icons.location_on_outlined,
                label: 'Stadium',
                value: stadium,
              ),
            ],
          ),
        ),

        // Result Badge in top-right corner
        if (matchResult.isNotEmpty)
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: _getResultColor(matchResult),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                matchResult,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _teamLogo(String logo) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E5E5), width: 1),
        image: logo.isNotEmpty
            ? DecorationImage(image: AssetImage(logo), fit: BoxFit.cover)
            : null,
      ),
      child: logo.isEmpty
          ? const Icon(Icons.flag, color: Color(0xFF999999), size: 20)
          : null,
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22, color: const Color(0xFF6B7280)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF6B7280),
                  fontWeight: FontWeight.w400,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF000000),
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _getResultColor(String result) {
    switch (result.toLowerCase()) {
      case 'win':
        return const Color(0xFF22C55E);
      case 'loss':
        return const Color(0xFFEF4444);
      case 'draw':
        return const Color(0xFFF59E0B);
      default:
        return const Color(0xFF666666);
    }
  }
}
