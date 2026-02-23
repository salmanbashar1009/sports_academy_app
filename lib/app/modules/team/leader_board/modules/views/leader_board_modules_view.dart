import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../routes/app_pages.dart';
import '../controllers/leader_board_modules_controller.dart';
import 'card_widgets.dart';

/// NOTE: This view is displayed in the "Team" tab (due to swapped content)
/// It shows simple player cards WITHOUT stats
/// The "Leaderboard" tab shows the Team Roster content WITH stats
class LeaderBoardModulesView extends GetView<LeaderBoardModulesController> {
  LeaderBoardModulesView({super.key});

  final RxString searchQuery = ''.obs;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return Center(
          child: CircularProgressIndicator(color: AppColors.primaryColor),
        );
      }

      if (controller.attendanceData.isEmpty) {
        return Center(
          child: Text(
            'No attendance data available',
            style: TextStyle(fontSize: 16.sp, color: Colors.grey[600]),
          ),
        );
      }

      // Filter attendance records based on search query
      final filteredRecords = controller.attendanceData
          .where(
            (record) =>
                record.fullName.toLowerCase().contains(searchQuery.value) ||
                record.playerId.toLowerCase().contains(searchQuery.value),
          )
          .toList();

      // Sort alphabetically by full name (A-Z ascending order)
      filteredRecords.sort((a, b) => a.fullName.compareTo(b.fullName));

      return Column(
        children: [
          /// -------------------- Search Bar --------------------
          Padding(
            padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 12.h),
            child: TextField(
              onChanged: (value) {
                searchQuery.value = value.toLowerCase();
              },
              decoration: InputDecoration(
                hintText: 'Search players...',
                hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14.sp),
                prefixIcon: Icon(
                  Icons.search,
                  color: AppColors.greyColor,
                  size: 20.sp,
                ),
                suffixIcon: searchQuery.value.isNotEmpty
                    ? GestureDetector(
                        onTap: () {
                          searchQuery.value = '';
                        },
                        child: Icon(
                          Icons.close,
                          color: AppColors.greyColor,
                          size: 18.sp,
                        ),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(
                    color: Color.fromARGB(113, 47, 126, 166),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(
                    color: Color.fromARGB(113, 47, 126, 166),
                    width: 1.5,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(
                    color: Color.fromARGB(113, 47, 126, 166),
                  ),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),

          /// -------------------- Attendance List --------------------
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filteredRecords.length,
            itemBuilder: (context, index) {
              final record = filteredRecords[index];
              return SimpleTeamPlayerCard(
                record: record,
                index: index + 1,
                onTap: () {
                  // Navigate to player profile with playerId parameter
                  debugPrint(
                    '📋 Navigating to player profile: ${record.playerId}',
                  );
                  Get.toNamed(
                    Routes.PLAYER_PROFILE,
                    parameters: {'playerId': record.playerId},
                  );
                },
              );
            },
          ),

          // Bottom spacer so last list items are not obscured by persistent nav bars
          SizedBox(height: 65.h),
        ],
      );
    });
  }
}
