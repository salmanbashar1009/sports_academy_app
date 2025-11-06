// Media Gallery Screen
import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/session_details/controllers/session_details_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../data/models/session_details/media_item_model.dart';

class MediaSection extends StatelessWidget {
  const MediaSection({super.key});

  @override
  Widget build(BuildContext context) {
    final SessionDetailsController controller = Get.put(SessionDetailsController());

    return Container(
      height: 320.h,
      padding: EdgeInsets.all(8.r),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Color(0xFFFFD6A7).withAlpha(128)),
        gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFD6A6).withAlpha(78),
              Color(0xFFFFF9F5)
            ]),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 16.r,
            spreadRadius: 0,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
               Text(
                'Media',
                style: Theme.of(context).textTheme.bodyLarge
              ),
              InkWell(
                onTap: () => controller.shareMedia(),
                child: Container(
                  padding:  EdgeInsets.all(10.r),
                  decoration: BoxDecoration(
                    color: Colors.white,
                   shape: BoxShape.circle
                  ),
                  child:  Icon(
                    Icons.ios_share_outlined,
                    color: Color(0xFF1E546E),
                    size: 20.r,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h,),

          Container(
            height: 1.h,
            color: AppColors.primaryColor,
          ),

          // Media Grid
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (controller.mediaItems.isEmpty) {
                return const Center(
                  child: Text(
                    'No media items',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                );
              }

              return GridView.builder(
                gridDelegate: const  SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 1.1,
                ),
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: controller.mediaItems.length,
                itemBuilder: (context, index) {
                  final item = controller.mediaItems[index];
                  return MediaItemCard(
                    item: item,
                    onTap: () {
                      // Get.to(
                      //       () => MediaDetailScreen(item: item),
                      //   transition: Transition.zoom,
                      // );
                    },
                    onLongPress: () {
                      _showDeleteDialog(context, controller, item.id);
                    },
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, SessionDetailsController controller, String id) {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Media'),
        content: const Text('Are you sure you want to delete this media item?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              controller.removeMediaItem(id);
              Get.back();
              Get.snackbar(
                'Deleted',
                'Media item removed',
                snackPosition: SnackPosition.BOTTOM,
                duration: const Duration(seconds: 2),
                backgroundColor: Colors.red,
                colorText: Colors.white,
              );
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  // void _addNewMedia(SessionDetailsController controller) {
  //   final newItem = MediaItem(
  //     id: DateTime.now().millisecondsSinceEpoch.toString(),
  //     imageUrl: 'https://images.unsplash.com/photo-1551958219-acbc608c6377?w=400',
  //     title: 'New Activity',
  //     uploadedAt: DateTime.now(),
  //   );
  //
  //   controller.addMediaItem(newItem);
  //
  //   Get.snackbar(
  //     'Added',
  //     'New media item added',
  //     snackPosition: SnackPosition.BOTTOM,
  //     duration: const Duration(seconds: 2),
  //     backgroundColor: Colors.green,
  //     colorText: Colors.white,
  //   );
  // }
}

// Media Item Card Widget
class MediaItemCard extends StatelessWidget {
  final MediaItem item;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const MediaItemCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(28),
              blurRadius: 8.r,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                item.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey.shade300,
                    child: const Icon(
                      Icons.image,
                      size: 50,
                      color: Colors.grey,
                    ),
                  );
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    color: Colors.grey.shade200,
                    child: Center(
                      child: CircularProgressIndicator(
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                            : null,
                      ),
                    ),
                  );
                },
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withAlpha(78),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
