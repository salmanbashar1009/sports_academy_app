import 'package:bikelog_strive_app/app/modules/match_media/controllers/match_media_controller.dart';
import 'package:bikelog_strive_app/app/shared_widgets/dynamic_tab_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_images.dart';
import '../../../core/utils/utils.dart';
import '../../../shared_widgets/custom_video_player.dart';

class MatchMediaView extends GetView<MatchMediaController> {
  const MatchMediaView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        spacing: 24..h,
        children: [
          Utils.buildAppBarTitle(
            context: context,
            title: 'Match Media Gallery',
            icon: Icons.photo_library_outlined,
            iconColor: Color(0xFF1E546E),
          ),
          Padding(
            padding:  EdgeInsets.symmetric(horizontal:  20.w),
            child: Column(
              spacing: 24..h,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Image.asset(AppImages.colorLogo, width: 54.w, height: 27.h),
                    SizedBox(width: 8.w),
                    Text(
                      "Match Media Gallery",
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Color(0xFF1E546E),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                Obx(()=>DynamicTabBar(
                  tabs: controller.tabs,
                  selectedIndex: controller.selectedTabIndex.value,
                  onTabChanged: (index) => controller.changeTab(index),
                ),),
                CustomVideoPlayer(
                  // Using a sample video URL
                  videoUrl:
                  'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
                  autoPlay: false,
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
