// ignore_for_file: deprecated_member_use

import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

class MatchCard extends StatelessWidget {
  final String clubName;
  final String statusLabel;
  final Color statusColor;
  final String dateLabel;
  final String locationLabel;
  final String categoryLabel;
  final String resultLabel;
  final VoidCallback? onTap;
  final String? buttonTitle;
  // final VoidCallback? onView;
  final IconData leadingIcon;
  final Color? buttonColor;

  const MatchCard({
    super.key,
    required this.clubName,
    this.statusLabel = '',
    this.statusColor = AppColors.completedMatchStatusBg,
    required this.dateLabel,
    required this.locationLabel,
    required this.categoryLabel,
    this.resultLabel = '',
    this.onTap,
    this.buttonTitle ,
    this.buttonColor,
    // this.onView,
    this.leadingIcon = Icons.sports_cricket,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15.0),
      child: Container(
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
            // Header Row
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      statusLabel,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.completedMatchStatusText,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 14),

            // Info rows
            _infoRow(text: dateLabel, icon: Icons.calendar_today_outlined),
            _infoRow(text: locationLabel, icon: Icons.location_on_outlined),
            _infoRow(text: categoryLabel, icon: Icons.emoji_events_outlined),
            resultLabel.isEmpty
                ? SizedBox.shrink()
                : _infoRow(
                    text: resultLabel,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: onTap,
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: buttonColor ?? AppColors.completedMatchEditButtonBg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: AppColors.completedMatchEditButtonBorder,
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      buttonTitle ?? 'View & Edit',
                      style: const TextStyle(
                        color: AppColors.completedMatchEditButtonText,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                // const SizedBox(width: 14),
                // Expanded(
                //   child: ElevatedButton(
                //     onPressed: onView,
                //     style: ElevatedButton.styleFrom(
                //       elevation: 0,
                //       backgroundColor: AppColors.completedMatchViewButtonBg,
                //       shape: RoundedRectangleBorder(
                //         borderRadius: BorderRadius.circular(12),
                //         side: BorderSide(
                //           color: AppColors.completedMatchViewButtonBorder,
                //         ),
                //       ),
                //       padding: const EdgeInsets.symmetric(vertical: 14),
                //     ),
                //     child: const Text(
                //       'View',
                //       style: TextStyle(
                //         color: AppColors.completedMatchViewButtonText,
                //         fontSize: 16,
                //         fontWeight: FontWeight.w600,
                //       ),
                //     ),
                //   ),
                // ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow({required String text, IconData? icon, TextStyle? style}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          icon != null
              ? Icon(icon, size: 18, color: AppColors.completedMatchInfoIcon)
              : const SizedBox.shrink(),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style:
                  style ??
                  const TextStyle(
                    fontSize: 15,
                    color: AppColors.completedMatchInfoText,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
