import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/session_form/controllers/session_form_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class PlayerSelectionDialog extends StatelessWidget {
  PlayerSelectionDialog({super.key});

  final controller = Get.find<SessionFormController>();
  final allSelected = false.obs;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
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
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16.h),
            // Select All / Deselect All Button
            Obx(
              () => SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (allSelected.value) {
                      // Deselect all
                      controller.players.clear();
                      allSelected.value = false;
                    } else {
                      // Select all
                      for (var player in controller.allMockPlayers) {
                        final name = player['name'] ?? '';
                        if (!controller.players.contains(name)) {
                          controller.players.add(name);
                        }
                      }
                      allSelected.value = true;
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    padding: EdgeInsets.symmetric(vertical: 12.h),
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
                  itemCount: controller.allMockPlayers.length,
                  itemBuilder: (context, index) {
                    final player = controller.allMockPlayers[index];
                    final name = player['name'] ?? '';
                    final image = player['image'] ?? '';
                    final position = player['position'] ?? '';

                    return Obx(() {
                      final isSelected = controller.players.contains(name);
                      return GestureDetector(
                        onTap: () => controller.togglePlayerSelection(name),
                        child: Container(
                          margin: EdgeInsets.only(bottom: 12.h),
                          padding: EdgeInsets.all(12.r),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.secondaryColor.withOpacity(0.1)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.secondaryColor
                                  : AppColors.strokeColor,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.shadowColor.withOpacity(0.05),
                                blurRadius: 5,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 20.r,
                                backgroundImage: NetworkImage(image),
                                backgroundColor: Colors.grey.shade200,
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                    Text(
                                      position,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: AppColors.greyColor,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              if (isSelected)
                                Icon(
                                  Icons.check_circle,
                                  color: AppColors.secondaryColor,
                                  size: 24.r,
                                )
                              else
                                Icon(
                                  Icons.circle_outlined,
                                  color: AppColors.greyColor,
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
                  backgroundColor: AppColors.secondaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  padding: EdgeInsets.symmetric(vertical: 12.h),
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
    );
  }
}
