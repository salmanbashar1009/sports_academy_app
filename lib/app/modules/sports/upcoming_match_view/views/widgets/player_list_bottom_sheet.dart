import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../controllers/instruction_controller.dart';
import 'lineout/player_lineup_models.dart';

class PlayerListBottomSheet extends StatelessWidget {
  const PlayerListBottomSheet({
    super.key,
    required this.available,
    required this.instructionController,
    required this.item,
  });

  final List<LineupPlayer> available;
  final InstructionsController instructionController;
  final PlayerMatchupItem item;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: Column(
            children: [
              // Header
              Container(
                width: 40.w,
                height: 5.h,
                margin: EdgeInsets.only(bottom: 16.h),
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
              Text(
                "Select Player",
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textColor,
                ),
              ),
              SizedBox(height: 12.h),

              // Search bar (optional - nice to have)
              // TextField(...),

              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: available.length,
                  itemBuilder: (context, idx) {
                    final player = available[idx];
                    return ListTile(
                      leading: CircleAvatar(
                        radius: 22.r,
                        backgroundImage: player.imageUrl != null
                            ? NetworkImage(player.imageUrl!)
                            : null,
                        child: player.imageUrl == null
                            ? Text(
                          player.number.toString(),
                          style: TextStyle(fontSize: 14.sp),
                        )
                            : null,
                      ),
                      title: Text(
                        "${player.number}. ${player.name}",
                        style: TextStyle(fontSize: 15.sp),
                      ),
                      subtitle: player.imageUrl != null
                          ? Text(
                        "Tap to select",
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.grey,
                        ),
                      )
                          : null,
                      onTap: () {
                        instructionController.assignPlayerToMatchup(
                          item.id,
                          player,
                        );
                        Navigator.pop(context); // close bottom sheet
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}