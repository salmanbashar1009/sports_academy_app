import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/data/models/match_media/gallery_item_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';

class GalleryItemCard extends StatelessWidget {
  final GalleryItem item;
  final bool isLarge;

  const GalleryItemCard({super.key, required this.item, this.isLarge = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6.r),
        border: Border.all(color: const Color(0xFF4A9FD8), width: 3.w),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3.r),
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            // Image
            Utils.isValidImageUrl(item.url)
                ? Image.network(
                    item.url,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: AppColors.strokeColor,
                        child: Icon(Icons.person, size: 36.r),
                      );
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        color: AppColors.strokeColor,
                        child: const Center(child: CircularProgressIndicator()),
                      );
                    },
                  )
                : Container(
                    color: AppColors.strokeColor,
                    child: Icon(Icons.person, size: 36.r),
                  ),

            // Video play button overlay
            if (item.isVideo)
              Center(
                child: Container(
                  padding: EdgeInsets.all(isLarge ? 12.r : 8.r),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4A9FD8).withAlpha(200),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: isLarge ? 60 : 32,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
