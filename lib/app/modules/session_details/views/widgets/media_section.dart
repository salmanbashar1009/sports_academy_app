import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';

class MediaSectionWidget extends StatelessWidget {
  final List<dynamic> mediaList;
  final VoidCallback? onViewMore;

  const MediaSectionWidget({
    super.key,
    required this.mediaList,
    this.onViewMore,
  });

  @override
  Widget build(BuildContext context) {
    // Only show section if there is media
    if (mediaList.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Media',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.textColor,
              ),
            ),
            SizedBox(height: 12.h),
            Container(
              padding: EdgeInsets.symmetric(vertical: 20.h),
              child: Center(
                child: Text(
                  'No media available',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w400,
                    color: AppColors.greyColor,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Media',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textColor,
                ),
              ),
              GestureDetector(
                onTap: onViewMore,
                child: Icon(
                  Icons.download_rounded,
                  size: 20.sp,
                  color: AppColors.primaryColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12.w,
              mainAxisSpacing: 12.h,
              childAspectRatio: 1.0,
            ),
            itemCount: mediaList.length,
            itemBuilder: (context, index) {
              return _buildMediaTile(mediaList[index]);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMediaTile(dynamic mediaItem) {
    // Handle different media formats
    final isVideo = mediaItem is Map && mediaItem['type'] == 'video';
    final url = mediaItem is Map ? mediaItem['url'] : mediaItem.toString();

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.r),
        color: Colors.grey[300],
      ),
      child: isVideo
          ? Center(
              child: Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withOpacity(0.5),
                ),
                child: Icon(
                  Icons.play_arrow,
                  color: Colors.white,
                  size: 20.sp,
                ),
              ),
            )
          : const SizedBox.expand(),
    );
  }
}
