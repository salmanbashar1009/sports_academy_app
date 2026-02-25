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
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7F2), // Light peach background
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: const Color(0xFFFFE4D4), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Media',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                  color: AppColors.textColor,
                ),
              ),
              GestureDetector(
                onTap: () {
                  // Handle upload
                },
                child: Container(
                  padding: EdgeInsets.all(8.r),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.ios_share_rounded, // Upload icon as per figma
                    size: 20.r,
                    color: const Color(0xFF2F7FA6),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          mediaList.isEmpty
              ? _buildSampleGrid()
              : GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12.w,
                    mainAxisSpacing: 12.h,
                    childAspectRatio: 1.2,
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

  Widget _buildSampleGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12.w,
      mainAxisSpacing: 12.h,
      childAspectRatio: 1.2,
      children: [
        _buildMediaTile('https://picsum.photos/id/1/200/300'),
        _buildMediaTile('https://picsum.photos/id/2/200/300'),
        _buildMediaTile('https://picsum.photos/id/3/200/300', isVideo: true),
        _buildMediaTile('https://picsum.photos/id/4/200/300', isVideo: true),
      ],
    );
  }

  Widget _buildMediaTile(dynamic mediaItem, {bool isVideo = false}) {
    final url = mediaItem is Map ? mediaItem['url'] : mediaItem.toString();
    final isActuallyVideo =
        (mediaItem is Map && mediaItem['type'] == 'video') || isVideo;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        image: DecorationImage(image: NetworkImage(url), fit: BoxFit.cover),
      ),
      child: isActuallyVideo
          ? Center(
              child: Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.4),
                ),
                child: Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 30.r,
                ),
              ),
            )
          : const SizedBox.expand(),
    );
  }
}
