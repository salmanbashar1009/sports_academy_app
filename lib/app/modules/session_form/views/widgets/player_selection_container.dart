import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/session_form/controllers/session_form_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class PlayerSelectionContainer extends StatelessWidget {
  PlayerSelectionContainer({super.key});

  final SessionFormController controller = Get.put(SessionFormController());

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
          child: Obx(
            () => Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ...controller.players.map(
                  (player) => PlayerTag(
                    name: player,
                    onDelete: () => controller.removePlayer(player),
                  ),
                ),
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
            ),
          ),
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
      // margin: EdgeInsets.only(top:2.h),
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
