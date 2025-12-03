import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football/upcoming_match_view/views/widgets/lineout/player_lineup_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ReserveCard extends StatelessWidget {
  final LineupPlayer? player; 
  final VoidCallback onTap;
  final bool isHighlighted;

  const ReserveCard({
    super.key,
    this.player,
    required this.onTap,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100.w,
        height: 120.h,
        decoration: BoxDecoration(
          color: isHighlighted ? Colors.yellow.withOpacity(0.3) : Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isHighlighted ? Colors.yellow : Colors.grey.shade300,
            width: isHighlighted ? 3 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isHighlighted 
                  ? Colors.yellow.withOpacity(0.3)
                  : Colors.black.withOpacity(0.1),
              blurRadius: isHighlighted ? 10 : 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: player != null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 25.r,
                    backgroundImage: NetworkImage(player!.imageUrl),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    player!.name,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '#${player!.number}',
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: Colors.grey,
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.person_add_outlined,
                    size: 40.sp,
                    color: Colors.grey.shade400,
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'Drop Here',
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}