import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../home/coach/controllers/home_controller.dart';
import '../controllers/leader_board_modules_controller.dart';
import 'card_widgets.dart'; // PlayerProfileCardleader import

class LeaderBoardModulesView extends GetView<LeaderBoardModulesController> {
  LeaderBoardModulesView({super.key});

  final HomeController homeController = Get.put(HomeController());
  final RxString searchQuery = ''.obs;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Sort players by attendance (descending)
      final sortedPlayers = List.from(homeController.players);
      sortedPlayers.sort((a, b) => b.attendance.compareTo(a.attendance));

      // Filter players based on search query
      final filteredPlayers = sortedPlayers
          .where(
            (player) => player.name.toLowerCase().contains(searchQuery.value),
          )
          .toList();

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

          /// -------------------- Player List --------------------
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filteredPlayers.length,
            itemBuilder: (context, index) {
              final player = filteredPlayers[index];
              return PlayerProfileCardleader(
                player: player,
                onTap: () {
                  // Navigate to player details page
                },
              );
            },
          ),
        ],
      );
    });
  }
}
