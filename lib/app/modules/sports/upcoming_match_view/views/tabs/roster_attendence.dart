import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/sports/upcoming_match_view/controllers/upcoming_match_view_controller.dart';
import 'package:bikelog_strive_app/app/shared_widgets/player_stats_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';

class RosterAttendanceTab extends StatelessWidget {
  const RosterAttendanceTab({super.key});

  /// Convert API attendance status to PlayerStatus enum
  PlayerStatus _mapAttendanceStatus(bool? isAttending, dynamic absenceReason) {
    if (isAttending == true) {
      return PlayerStatus.confirmed;
    } else if (isAttending == false || absenceReason != null) {
      return PlayerStatus.notConfirmed;
    } else {
      return PlayerStatus.pending;
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<UpcomingMatchViewController>();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Obx(
        () => Skeletonizer(
          justifyMultiLineText: true,
          enabled: controller.isLoading.value,
          // containersColor: AppColors.borderColor,
          effect: ShimmerEffect(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            duration: const Duration(seconds: 1),
          ),
          ignorePointers: true, // Block interactions during loading
          child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppColors.completedMatchEditButtonBorder,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Section
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 16.0,
                          horizontal: 20.0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Team Roster',
                              style: TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text(
                              'Track Player availability',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Players List from API
                      controller.attendanceDetails.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Text(
                                'No players in roster',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                            )
                          : Column(
                              children: controller.attendanceDetails.map((
                                attendance,
                              ) {
                                final playerName =
                                    '${attendance['firstName']} ${attendance['lastName']}'
                                        .trim();
                                final status = _mapAttendanceStatus(
                                  attendance['isAttending'],
                                  attendance['absenceReason'],
                                );

                                return PlayerStatusCard(
                                  name: playerName.isNotEmpty
                                      ? playerName
                                      : 'Player',
                                  role: 'Player',
                                  status: status,
                                  onTap: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          '$playerName - Status: ${status.toString().split('.').last}',
                                        ),
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                  },
                                );
                              }).toList(),
                            ),

                      const Divider(),

                      // Footer Section - Attendance Stats
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 10.0,
                          horizontal: 20.0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              children: [
                                Text(
                                  controller.attendanceDetails
                                      .where((a) => a['isAttending'] == true)
                                      .length
                                      .toString(),
                                  style: const TextStyle(
                                    fontSize: 35,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.rosterGreen,
                                  ),
                                ),
                                const Text(
                                  'Confirmed',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              children: [
                                Text(
                                  controller.attendanceDetails
                                      .where((a) => a['isAttending'] == null && a['absenceReason'] == null)
                                      .length
                                      .toString(),
                                  style: const TextStyle(
                                    fontSize: 35,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.rosterOrange,
                                  ),
                                ),
                                const Text(
                                  'Pending',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                const SizedBox(height: 4),
                              ],
                            ),
                            Column(
                              children: [
                                Text(
                                  controller.attendanceDetails
                                      .where((a) => a['isAttending'] == false || a['absenceReason'] != null)
                                      .length
                                      .toString(),
                                  style: const TextStyle(
                                    fontSize: 35,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.rosterRed,
                                  ),
                                ),
                                const Text(
                                  'Denied',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class PlayerInfo {
  final String name;
  final String role;
  final PlayerStatus status;

  PlayerInfo(this.name, this.role, this.status);
}
