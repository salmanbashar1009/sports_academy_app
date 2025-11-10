// ignore_for_file: deprecated_member_use

import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football-upcoming/completedmatch/controllers/completedmatch_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';


// MatchTab enum definition should be accessible here

class MatchTabSlider extends GetView<CompletedmatchController> {
  const MatchTabSlider({super.key});
  
  // The Build method now returns an Obx widget to react to the controller's selectedTab
  @override
  Widget build(BuildContext context) {
    return Obx(
      () {
        // Obx rebuilds this widget when controller.selectedTab.value changes
        return Container(
          // ... (Existing Container styling)
          padding: const EdgeInsets.all(4.0), 
          margin: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: AppColors.whiteOpacity.withOpacity(0.5), 
            borderRadius: BorderRadius.circular(30.0), 
          ),
          child: Row(
            mainAxisSize: MainAxisSize.max, 
            children: [
              // Upcoming Matches Tab
              _buildTab(
                context, // Pass context if needed, but not strictly necessary here
                icon: Icons.calendar_today_outlined,
                label: 'Upcoming Matches',
                count: 3, // These should come from the controller eventually: controller.upcomingMatches.length
                tab: MatchTab.upcoming,
                isSelected: controller.selectedTab.value == MatchTab.upcoming, // Read state
                onTap: () => controller.setSelectedTab(MatchTab.upcoming),    // Write state
              ),
              
              // Completed Matches Tab
              _buildTab(
                context,
                icon: Icons.emoji_events_outlined,
                label: 'Completed Matches',
                count: 4, // These should come from the controller: controller.completedMatches.length
                tab: MatchTab.completed,
                isSelected: controller.selectedTab.value == MatchTab.completed, // Read state
                onTap: () => controller.setSelectedTab(MatchTab.completed),    // Write state
              ),

              
            ],
          ),
        );
      },
    );
  }

  /// Reusable method to build a single selectable tab.
  Widget _buildTab(
    BuildContext context, 
    {
    required IconData icon,
    required String label,
    required int count,
    required MatchTab tab,
    required bool isSelected,
    required VoidCallback onTap, // New parameter for click action
  }) {
    // ... (Your existing styling logic using the new 'isSelected' bool)
    final Color backgroundColor = isSelected ? AppColors.primaryColor : AppColors.transparent;
    final Color contentColor = isSelected ? AppColors.textColor : AppColors.lightGreyColor;
    final Color countBackgroundColor = isSelected ? AppColors.whiteOpacity : AppColors.primaryColor;

    return Expanded(
      child: GestureDetector(
        onTap: onTap, // Use the provided onTap callback
        child: Container(
          // ... (Your existing styling for Container)
          height: 40.0, 
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(30.0),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      spreadRadius: 0,
                      blurRadius: 5,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null, 
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start, 
            children: [
              // Icon
              Icon(icon, color: contentColor, size: 17),
              const SizedBox(width: 3.0),
              // Label
              Text(
                label,
                style: TextStyle(
                  color: contentColor,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  fontSize: 12,
                ),
              ),
              const Spacer(), 
              // Count Indicator
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                decoration: BoxDecoration(
                  color: countBackgroundColor,
                  borderRadius: BorderRadius.circular(6.0),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    color: contentColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12.0,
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