import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/utils.dart';
import '../controllers/archive_season_controller.dart';
import 'archived_matches_view.dart';
import 'archived_players_view.dart';
import 'archived_stats_view.dart';
import 'archived_training_view.dart';

class ArchiveSeasonScreen extends GetView<ArchiveSeasonController> {
  const ArchiveSeasonScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(70.h),
        child: Utils.buildAppBarTitle(
          context: context,
          title: "Archive Season",
          iconPath: 'assets/icons/aboutus.png',
        ),
      ),
      body: Obx(() => Stack(
        children: [
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Dropdown for season selection
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: controller.selectedSeason.value,
                        isExpanded: true,
                        icon: Icon(Icons.keyboard_arrow_down, color: Colors.grey[600]),
                        style: const TextStyle(
                          fontSize: 15,
                          color: Colors.black87,
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'Current Season (2026)',
                            child: Text('Current Season (2026)'),
                          ),
                          DropdownMenuItem(
                            value: '2025 (Archived)',
                            child: Text('2025 (Archived)'),
                          ),
                          DropdownMenuItem(
                            value: '2024 (Archived)',
                            child: Text('2024 (Archived)'),
                          ),
                        ],
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            controller.changeSeason(newValue);
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Archived Season Overview Title
                  const Text(
                    'Archived Season Overview (2025)',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Trainings Card
                  _buildStatCard(
                    context: context,
                    label: 'Trainings:',
                    value: '${controller.trainingsCompleted.value} Completed',
                    onView: () {
                      Get.to(() => ArchivedTrainingsScreen());
                    },
                  ),
                  const SizedBox(height: 12),

                  // Matches Card
                  _buildStatCard(
                    context: context,
                    label: 'Matches:',
                    value: '${controller.matchesCompleted.value} Completed',
                    onView: () {
                      Get.to(() => ArchivedMatchesScreen());
                    },
                  ),
                  const SizedBox(height: 12),

                  // Players Card
                  _buildStatCard(
                    context: context,
                    label: 'Players:',
                    value: '${controller.totalPlayers.value} Profiles',
                    onView: () {
                      Get.to(() => ArchivedPlayerProfilesScreen());
                    },
                  ),
                  const SizedBox(height: 12),

                  // Stats Card
                  _buildStatCard(
                    context: context,
                    label: 'Stats:',
                    value: '${controller.averageAttendance.value}% Avg Attendance',
                    onView: () {
                      Get.to(() => ArchivedPlayerStatsScreen());
                    },
                  ),
                  const SizedBox(height: 12),

                  // Duration Card
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Text(
                          'Duration:',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          controller.seasonDuration.value,
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Info Text
                  Text(
                    'This data is archived and cannot be edited.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Restore Button
                  SizedBox(
                    width: double.infinity,
                    child: Utils.primaryButton(
                      context: context,
                      backgroundColor: AppColors.tertiaryColor,
                      radius: 18.r,
                      title: 'Restore Season Data',
                      fontSize: 16.sp,
                      textColor: Colors.black87,
                      onTap: () async {
                        await controller.restoreSeason();
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Bottom Info
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 16,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Archived data cannot be edited',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      )),
    );
  }

  Widget _buildStatCard({
    required BuildContext context,
    required String label,
    required String value,
    required VoidCallback onView,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey[600],
              ),
            ),
          ),
          ElevatedButton(
            onPressed: onView,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.secondaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
              elevation: 0,
            ),
            child: const Text(
              'View',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}