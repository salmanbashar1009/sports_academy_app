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
    // Sample media items for design (to be replaced with actual API data)
    final sampleMedia = [
      {'type': 'image', 'url': 'https://via.placeholder.com/150'},
      {'type': 'image', 'url': 'https://via.placeholder.com/150'},
      {'type': 'image', 'url': 'https://via.placeholder.com/150'},
      {'type': 'video', 'url': 'https://via.placeholder.com/150'},
    ];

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
            itemCount: sampleMedia.length,
            itemBuilder: (context, index) {
              return _buildMediaTile(sampleMedia[index]);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMediaTile(Map<String, dynamic> media) {
    final isVideo = media['type'] == 'video';

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.r),
        color: Colors.grey[300],
        image: DecorationImage(
          image: NetworkImage(media['url']),
          fit: BoxFit.cover,
        ),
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
