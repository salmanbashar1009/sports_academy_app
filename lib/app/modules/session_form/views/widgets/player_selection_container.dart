import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/session_form/controllers/session_form_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class PlayerSelectionContainer extends StatelessWidget {
  PlayerSelectionContainer({super.key});

  final SessionFormController controller = Get.put(SessionFormController());
  final allSelected = false.obs;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Player Selection (Multi-select)',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w500,
            color: AppColors.greyColor,
          ),
        ),
        SizedBox(height: 2.h),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(color: AppColors.strokeColor),
          ),
          child: Obx(() {
            final isGym =
                controller.selectedSessionType.value == 'GYM' ||
                controller.selectedMember.value ==
                    'Strength & Conditioning coach';
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ...controller.players.map(
                  (player) => PlayerTag(
                    name: player,
                    onDelete: () => controller.removePlayer(player),
                  ),
                ),
                if (isGym)
                  GestureDetector(
                    onTap: () {
                      Get.dialog(
                        StatefulBuilder(
                          builder: (context, setState) => Dialog(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                            child: Container(
                              padding: EdgeInsets.all(16.w),
                              height: 500.h,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    'Select Players',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  SizedBox(height: 16.h),
                                  Obx(
                                    () => SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton(
                                        onPressed: () {
                                          if (allSelected.value) {
                                            controller.players.clear();
                                            allSelected.value = false;
                                          } else {
                                            for (var player
                                                in controller.allMockPlayers) {
                                              final name = player['name'] ?? '';
                                              if (!controller.players.contains(
                                                name,
                                              )) {
                                                controller.players.add(name);
                                              }
                                            }
                                            allSelected.value = true;
                                          }
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              AppColors.secondaryColor,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              10.r,
                                            ),
                                          ),
                                          padding: EdgeInsets.symmetric(
                                            vertical: 12.h,
                                          ),
                                        ),
                                        child: Text(
                                          allSelected.value
                                              ? 'Deselect All Players'
                                              : 'Select All Players',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 12.h),
                                  Expanded(
                                    child: Obx(
                                      () => ListView.builder(
                                        itemCount:
                                            controller.allMockPlayers.length,
                                        itemBuilder: (context, index) {
                                          final player =
                                              controller.allMockPlayers[index];
                                          final name = player['name'] ?? '';
                                          final image = player['image'] ?? '';
                                          final position =
                                              player['position'] ?? '';

                                          return Obx(() {
                                            final isSelected = controller
                                                .players
                                                .contains(name);
                                            return GestureDetector(
                                              onTap: () => controller
                                                  .togglePlayerSelection(name),
                                              child: Container(
                                                margin: EdgeInsets.only(
                                                  bottom: 12.h,
                                                ),
                                                padding: EdgeInsets.all(12.r),
                                                decoration: BoxDecoration(
                                                  color: isSelected
                                                      ? AppColors.secondaryColor
                                                            .withOpacity(0.1)
                                                      : Colors.white,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        12.r,
                                                      ),
                                                  border: Border.all(
                                                    color: isSelected
                                                        ? AppColors
                                                              .secondaryColor
                                                        : AppColors.strokeColor,
                                                  ),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: AppColors
                                                          .shadowColor
                                                          .withOpacity(0.05),
                                                      blurRadius: 5,
                                                      offset: const Offset(
                                                        0,
                                                        2,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                child: Row(
                                                  children: [
                                                    CircleAvatar(
                                                      radius: 20.r,
                                                      backgroundImage:
                                                          NetworkImage(image),
                                                      backgroundColor:
                                                          Colors.grey.shade200,
                                                    ),
                                                    SizedBox(width: 12.w),
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            name,
                                                            style: Theme.of(context)
                                                                .textTheme
                                                                .bodyMedium
                                                                ?.copyWith(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                ),
                                                          ),
                                                          Text(
                                                            position,
                                                            style: Theme.of(context)
                                                                .textTheme
                                                                .bodySmall
                                                                ?.copyWith(
                                                                  color: AppColors
                                                                      .greyColor,
                                                                ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    if (isSelected)
                                                      Icon(
                                                        Icons.check_circle,
                                                        color: AppColors
                                                            .secondaryColor,
                                                        size: 24.r,
                                                      )
                                                    else
                                                      Icon(
                                                        Icons.circle_outlined,
                                                        color:
                                                            AppColors.greyColor,
                                                        size: 24.r,
                                                      ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          });
                                        },
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 16.h),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed: () => Get.back(),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            AppColors.secondaryColor,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            10.r,
                                          ),
                                        ),
                                        padding: EdgeInsets.symmetric(
                                          vertical: 12.h,
                                        ),
                                      ),
                                      child: Text(
                                        'Done',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16.sp,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 6.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(color: AppColors.secondaryColor),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.add,
                            size: 18.r,
                            color: AppColors.secondaryColor,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            'Select Players',
                            style: TextStyle(
                              color: AppColors.secondaryColor,
                              fontWeight: FontWeight.w500,
                              fontSize: 12.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  SizedBox(
                    width: 150.w,
                    child: TextField(
                      controller: controller.playerSelectionTextController,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Type name...',
                        hintStyle: Theme.of(context).textTheme.bodySmall,
                        isDense: true,
                      ),
                      style: Theme.of(context).textTheme.bodyMedium,
                      onSubmitted: (value) {
                        controller.addPlayer(value);
                      },
                    ),
                  ),
              ],
            );
          }),
        ),
      ],
    );
  }
}

class PlayerTag extends StatelessWidget {
  final String name;
  final VoidCallback onDelete;

  const PlayerTag({super.key, required this.name, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: Color(0xFFD8D8D8).withAlpha(80),
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            name,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.greyColor,
              fontWeight: FontWeight.w400,
            ),
          ),
          SizedBox(width: 5.w),
          GestureDetector(
            onTap: onDelete,
            child: const Icon(Icons.close, size: 18, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}
