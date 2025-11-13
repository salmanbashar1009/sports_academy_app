// ignore_for_file: deprecated_member_use

import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

class CompletedMatchCard extends StatelessWidget {
  final String clubName;
  final String statusLabel;
  final Color statusColor;
  final String dateLabel;
  final String locationLabel;
  final String categoryLabel;
  final VoidCallback? onEdit;
  final VoidCallback? onView;
  final IconData leadingIcon;

  const CompletedMatchCard({
    super.key,
    required this.clubName,
    this.statusLabel = '',
    this.statusColor = AppColors.completedMatchStatusBg,
    required this.dateLabel,
    required this.locationLabel,
    required this.categoryLabel,
    this.onEdit,
    this.onView,
    this.leadingIcon = Icons.sports_cricket,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.completedMatchCardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.strokeColor),
        boxShadow: [
          BoxShadow(
            color: AppColors.blackOpacity.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.completedMatchIconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  leadingIcon,
                  size: 18,
                  color: AppColors.completedMatchIcon,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  clubName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.completedMatchTitle,
                  ),
                ),
              ),
              if (statusLabel.isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    statusLabel,
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.completedMatchStatusText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          _infoRow(Icons.calendar_today_outlined, dateLabel),
          const SizedBox(height: 10),
          _infoRow(Icons.location_on_outlined, locationLabel),
          const SizedBox(height: 10),
          _infoRow(Icons.emoji_events_outlined, categoryLabel),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: onEdit,
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: AppColors.completedMatchEditButtonBg,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                          color: AppColors.completedMatchEditButtonBorder),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text(
                    'Edit',
                    style: TextStyle(
                      color: AppColors.completedMatchEditButtonText,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: ElevatedButton(
                  onPressed: onView,
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: AppColors.completedMatchViewButtonBg,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                          color: AppColors.completedMatchViewButtonBorder),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text(
                    'View',
                    style: TextStyle(
                      color: AppColors.completedMatchViewButtonText,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.completedMatchInfoIcon),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 15,
              color: AppColors.completedMatchInfoText,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
