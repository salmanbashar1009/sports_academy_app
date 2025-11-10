import 'package:bikelog_strive_app/app/modules/match_media/controllers/match_media_controller.dart';
import 'package:bikelog_strive_app/app/modules/match_media/views/widgets/gallery_item_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';

class MediaGalleryLayout extends StatelessWidget {
  const MediaGalleryLayout({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(MatchMediaController());

    return Obx(() {
      if (controller.mediaItems.isEmpty) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      }

      return GridView.custom(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverQuiltedGridDelegate(
          crossAxisCount: 4,
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
          repeatPattern: QuiltedGridRepeatPattern.inverted,
          pattern: [
            QuiltedGridTile(2, 2),
            QuiltedGridTile(1, 1),
            QuiltedGridTile(1, 1),
            QuiltedGridTile(1, 2),
          ],
        ),

        childrenDelegate: SliverChildBuilderDelegate(
          childCount: controller.mediaItems.length,
              (context, index) => GalleryItemCard( item: controller.mediaItems[index],),
        ),
      );
    });
  }

}