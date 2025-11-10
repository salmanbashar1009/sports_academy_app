import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

/// Enum to define the confirmation status of a player
enum PlayerStatus {
  confirmed,
  pending,
  notConfirmed,
}

/// A reusable widget that displays player information with confirmation status
class PlayerStatusCard extends StatelessWidget {
  final String name;
  final String role;
  final PlayerStatus status;
  final VoidCallback? onTap;
  final Color? customBackgroundColor;

  const PlayerStatusCard({
    Key? key,
    required this.name,
    required this.role,
    required this.status,
    this.onTap,
    this.customBackgroundColor,
  }) : super(key: key);

  /// Get the icon based on status
  IconData _getStatusIcon() {
    switch (status) {
      case PlayerStatus.confirmed:
        return Icons.check_rounded;
      case PlayerStatus.pending:
        return Icons.watch_later_outlined;
      case PlayerStatus.notConfirmed:
        return Icons.close_rounded;
    }
  }

  /// Get the icon color based on status
  Color _getIconColor() {
    switch (status) {
      case PlayerStatus.confirmed:
        return const Color(0xFF10B981); // Green
      case PlayerStatus.pending:
        return const Color(0xFFF59E0B); // Yellow/Amber
      case PlayerStatus.notConfirmed:
        return const Color(0xFFEF4444); // Red
    }
  }

  /// Get the badge background color based on status
  Color _getBadgeBackgroundColor() {
    switch (status) {
      case PlayerStatus.confirmed:
        return const Color(0xFFD1FAE5); // Light Green
      case PlayerStatus.pending:
        return const Color(0xFFFEF3C7); // Light Yellow
      case PlayerStatus.notConfirmed:
        return const Color(0xFFFEE2E2); // Light Red
    }
  }

  /// Get the badge text color based on status
  Color _getBadgeTextColor() {
    switch (status) {
      case PlayerStatus.confirmed:
        return const Color(0xFF059669); // Dark Green
      case PlayerStatus.pending:
        return const Color(0xFFB45309); // Dark Yellow
      case PlayerStatus.notConfirmed:
        return const Color(0xFFDC2626); // Dark Red
    }
  }

  /// Get the status text
  String _getStatusText() {
    switch (status) {
      case PlayerStatus.confirmed:
        return 'Confirmed';
      case PlayerStatus.pending:
        return 'Confirmed';
      case PlayerStatus.notConfirmed:
        return 'Confirmed';
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
          color: customBackgroundColor ?? AppColors.primaryColor,
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Left Icon
              Icon(
                _getStatusIcon(),
                color: _getIconColor(),
                size: 24,
              ),
              const SizedBox(width: 16),

              // Center: Name and Role
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      role,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),

              // Right: Status Badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _getBadgeBackgroundColor(),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  _getStatusText(),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: _getBadgeTextColor(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}