import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/match_media_model/mathc_media_item.dart';

class MatchMediaController extends GetxController {


  var selectedTab = 0.obs; // 0: All, 1: Photos, 2: Videos
  var mediaItems = <MediaItem>[].obs;

  @override
  void onInit() {
    mediaItems.assignAll(dummyMedia);
    super.onInit();
  }

  void changeTab(int index) => selectedTab.value = index;

  List<MediaItem> get filteredMedia {
    if (selectedTab.value == 1) return mediaItems.where((m) => !m.isVideo).toList();
    if (selectedTab.value == 2) return mediaItems.where((m) => m.isVideo).toList();
    return mediaItems;
  }

  void addMedia() {
    Get.snackbar('Add', 'Upload media from gallery/camera');
  }


  // final RxList<MediaItem> allMedia = <MediaItem>[].obs;
  // final Rx<FilterType> currentFilter = FilterType.all.obs;
  // final RxList<MediaItem> filteredMedia = <MediaItem>[].obs;
  // final Rx<MediaItem?> featuredVideo = Rx<MediaItem?>(null);
  //
  // @override
  // void onInit() {
  //   super.onInit();
  //   loadDummyData();
  //   filteredMedia.value = allMedia;
  //   // Set first video as featured
  //   featuredVideo.value = allMedia.firstWhereOrNull((item) => item.type == MediaType.video);
  // }
  //
  // void loadDummyData() {
  //   allMedia.value = [
  //     MediaItem(
  //       id: '1',
  //       url: 'https://picsum.photos/400/300?random=1',
  //       type: MediaType.photo,
  //     ),
  //     MediaItem(
  //       id: '2',
  //       url: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
  //       type: MediaType.video,
  //     ),
  //     MediaItem(
  //       id: '3',
  //       url: 'https://picsum.photos/400/300?random=3',
  //       type: MediaType.photo,
  //     ),
  //     MediaItem(
  //       id: '4',
  //       url: 'https://picsum.photos/400/300?random=4',
  //       type: MediaType.photo,
  //     ),
  //     MediaItem(
  //       id: '5',
  //       url: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
  //       type: MediaType.video,
  //     ),
  //     MediaItem(
  //       id: '6',
  //       url: 'https://picsum.photos/400/600?random=6',
  //       type: MediaType.photo,
  //     ),
  //     MediaItem(
  //       id: '7',
  //       url: 'https://picsum.photos/400/300?random=7',
  //       type: MediaType.photo,
  //     ),
  //     MediaItem(
  //       id: '8',
  //       url: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
  //       type: MediaType.video,
  //     ),
  //     MediaItem(
  //       id: '9',
  //       url: 'https://picsum.photos/400/300?random=9',
  //       type: MediaType.photo,
  //     ),
  //   ];
  //   filteredMedia.value = allMedia;
  // }
  //
  // void setFilter(FilterType filter) {
  //   currentFilter.value = filter;
  //   switch (filter) {
  //     case FilterType.all:
  //       filteredMedia.value = allMedia;
  //       break;
  //     case FilterType.photos:
  //       filteredMedia.value =
  //           allMedia.where((item) => item.type == MediaType.photo).toList();
  //       break;
  //     case FilterType.videos:
  //       filteredMedia.value =
  //           allMedia.where((item) => item.type == MediaType.video).toList();
  //       break;
  //   }
  //
  //   // Update featured video based on filter
  //   if (filter == FilterType.videos || filter == FilterType.all) {
  //     featuredVideo.value = filteredMedia.firstWhereOrNull((item) => item.type == MediaType.video);
  //   } else {
  //     featuredVideo.value = null;
  //   }
  // }
  //
  // void addMedia() {
  //   final newId = (allMedia.length + 1).toString();
  //   final newMedia = MediaItem(
  //     id: newId,
  //     url: allMedia.length % 3 == 0
  //         ? 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4'
  //         : 'https://picsum.photos/400/300?random=$newId',
  //     type: allMedia.length % 3 == 0 ? MediaType.video : MediaType.photo,
  //   );
  //   allMedia.add(newMedia);
  //   setFilter(currentFilter.value);
  //   Get.snackbar(
  //     'Success',
  //     'Media added successfully',
  //     snackPosition: SnackPosition.BOTTOM,
  //     duration: const Duration(seconds: 2),
  //     backgroundColor: Colors.green,
  //     colorText: Colors.white,
  //   );
  // }
  //
  // void deleteMedia(String id) {
  //   allMedia.removeWhere((item) => item.id == id);
  //   setFilter(currentFilter.value);
  //   Get.snackbar(
  //     'Deleted',
  //     'Media removed successfully',
  //     snackPosition: SnackPosition.BOTTOM,
  //     duration: const Duration(seconds: 2),
  //     backgroundColor: Colors.red,
  //     colorText: Colors.white,
  //   );
  }

  // void openMedia(MediaItem item) {
  //   if (item.type == MediaType.photo) {
  //     // Get.to(() => PhotoViewScreen(item: item));
  //   } else {
  //     // Get.to(() => VideoPlayerScreen(item: item));
  //   }
  // }
  //
  // void playFeaturedVideo(MediaItem item) {
  //   // Get.to(() => VideoPlayerScreen(item: item));
  // }

