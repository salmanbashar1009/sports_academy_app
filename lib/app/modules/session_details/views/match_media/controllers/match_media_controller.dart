import 'package:bikelog_strive_app/app/data/models/match_media/gallery_item_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';


class MatchMediaController extends GetxController {
  final RxInt selectedTabIndex = 0.obs;

  final List<String> tabs = ['All', 'Photos', 'Videos'];


  /// add media controller
  RxBool isAddMedia = false.obs;

  void toggleAddMedia(){
    isAddMedia.toggle();
  }

  void changeTab(int index) {
    selectedTabIndex.value = index;
    // Add your logic here (fetch data, update UI, etc.)
  }

  final RxList<GalleryItem> mediaItems = <GalleryItem>[].obs;

  void loadMedia() {
    mediaItems.value = [
      GalleryItem(
        url: 'https://images.unsplash.com/photo-1517649763962-0c623066013b?w=400',
        isVideo: false,
      ),
      GalleryItem(
        url: 'https://images.unsplash.com/photo-1461896836934-ffe607ba8211?w=400',
        isVideo: false,
      ),
      GalleryItem(
        url: 'https://images.unsplash.com/photo-1579952363873-27f3bade9f55?w=400',
        isVideo: false,
      ),
      GalleryItem(
        url: 'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=400',
        isVideo: false,
      ),
      GalleryItem(
        url: 'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?w=800',
        isVideo: true,
        isLarge: true,
      ),
      GalleryItem(
        url: 'https://images.unsplash.com/photo-1571902943202-507ec2618e8f?w=400',
        isVideo: false,
      ),
      GalleryItem(
        url: 'https://images.unsplash.com/photo-1518611012118-696072aa579a?w=400',
        isVideo: false,
      ),
      GalleryItem(
        url: 'https://images.unsplash.com/photo-1483721310020-03333e577078?w=400',
        isVideo: false,
      ),
      GalleryItem(
        url: 'https://images.unsplash.com/photo-1517836357463-d25dfeac3438?w=400',
        isVideo: false,
      ),
    ];
  }

  void onMediaTap(int index) {
    Get.snackbar(
      'Media Tapped',
      'You tapped ${mediaItems[index].isVideo ? "video" : "image"} at index $index',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }

  final RxList<String> taggedPlayers = <String>[].obs;
  final TextEditingController textController = TextEditingController();
  final FocusNode focusNode = FocusNode();

  void addTag(String name) {
    if (name.isEmpty) return;
    final formatted = name.trim();
    if (formatted.isNotEmpty && !taggedPlayers.contains(formatted)) {
      taggedPlayers.add(formatted);
      textController.clear();
      update(); // Optional: since we're using .obs
    }
  }

  void removeTag(String name) {
    taggedPlayers.remove(name);
  }

  @override
  void onClose() {
    textController.dispose();
    focusNode.dispose();
    super.onClose();
  }

  @override
  void onInit() {
    super.onInit();
    loadMedia();
  }

}


